package org.nayagram.qalbesalim;

import android.Manifest;
import android.app.Activity;
import android.app.AlarmManager;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.hardware.GeomagneticField;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.media.AudioAttributes;
import android.media.AudioFormat;
import android.media.AudioTrack;
import android.os.Build;
import android.os.SystemClock;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.os.VibratorManager;
import android.view.SoundEffectConstants;
import android.view.Surface;
import android.view.View;
import android.view.WindowManager;

import java.util.Calendar;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public final class QalbeNativeEngine implements SensorEventListener {
    private static final double KAABA_LAT = 21.422487;
    private static final double KAABA_LON = 39.826206;
    private static final String NAMAZ_CHANNEL_ID = QalbeReminderReceiver.CHANNEL_ID;
    private static final int REQ_POST_NOTIFICATIONS = 1042;

    private final Activity activity;
    private final SensorManager sensorManager;
    private final ExecutorService soundExecutor = Executors.newSingleThreadExecutor();

    private Sensor rotationSensor;
    private Sensor geomagneticRotationSensor;
    private Sensor gravitySensor;
    private Sensor accelerometer;
    private Sensor magnetometer;
    private Sensor magnetometerUncal;
    private Sensor legacyOrientationSensor;

    private final float[] gravity = new float[3];
    private final float[] geomagnetic = new float[3];
    private final float[] rotMat = new float[9];
    private final float[] remappedMat = new float[9];
    private final float[] orientAngles = new float[3];

    private boolean hasGravity = false;
    private boolean hasMagnetic = false;
    private long lastRotationVectorMs = 0L;
    private long lastGeoRotMs = 0L;
    private long lastAccelMagMs = 0L;
    private boolean hasSmoothedInit = false;
    private float smoothedAzimuth = 0f;
    private int lastAccuracy = SensorManager.SENSOR_STATUS_ACCURACY_MEDIUM;
    private String activeSensorName = "none";
    private float magneticDeclinationDeg = 0f;

    private boolean screenSecureEnabled = false;
    private volatile boolean soundEnabled = true;
    private volatile float soundVolume = 0.85f;

    public interface CompassListener {
        void onAzimuthChanged(double degrees);
    }

    private volatile CompassListener compassListener;

    @SuppressWarnings("deprecation")
    public QalbeNativeEngine(Activity activity) {
        this.activity = activity;
        SensorManager sm = null;
        try {
            sm = (SensorManager) activity.getSystemService(Context.SENSOR_SERVICE);
            if (sm != null) {
                this.rotationSensor = sm.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR);
                this.geomagneticRotationSensor = sm.getDefaultSensor(Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR);
                this.gravitySensor = sm.getDefaultSensor(Sensor.TYPE_GRAVITY);
                this.accelerometer = sm.getDefaultSensor(Sensor.TYPE_ACCELEROMETER);
                this.magnetometer = sm.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD);
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.JELLY_BEAN_MR2) {
                    this.magnetometerUncal = sm.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD_UNCALIBRATED);
                }
                this.legacyOrientationSensor = sm.getDefaultSensor(Sensor.TYPE_ORIENTATION);
            }
        } catch (Throwable ignored) {
        }
        this.sensorManager = sm;
        updateDeclination(23.8103, 90.4125);
        ensureNotificationChannel();
    }

    public void updateDeclination(double latDeg, double lonDeg) {
        try {
            GeomagneticField geo = new GeomagneticField(
                    (float) latDeg,
                    (float) lonDeg,
                    0f,
                    System.currentTimeMillis()
            );
            this.magneticDeclinationDeg = geo.getDeclination();
        } catch (Throwable ignored) {
            this.magneticDeclinationDeg = 0f;
        }
    }

    public void setSoundEnabled(boolean enabled) {
        this.soundEnabled = enabled;
    }

    public void setSoundVolume(float volume) {
        this.soundVolume = Math.max(0.0f, Math.min(1.0f, volume));
    }

    public boolean playSound(String type) {
        if (!soundEnabled) {
            return false;
        }
        final String soundType = type == null ? "click" : type;
        try {
            soundExecutor.execute(() -> playProceduralTone(soundType));
            return true;
        } catch (Throwable ignored) {
            try {
                activity.runOnUiThread(() -> {
                    View decor = activity.getWindow() != null ? activity.getWindow().getDecorView() : null;
                    if (decor != null) {
                        decor.playSoundEffect(SoundEffectConstants.CLICK);
                    }
                });
            } catch (Throwable ignored2) {
            }
            return false;
        }
    }

    private void playProceduralTone(String type) {
        AudioTrack track = null;
        try {
            final int sampleRate = 24000;
            final double durationSec;
            if ("tasbih".equals(type) || "tasbih_bead".equals(type)) {
                durationSec = 0.048;
            } else if ("complete".equals(type) || "victory".equals(type) || "tasbih_complete".equals(type)) {
                durationSec = 0.30;
            } else if ("qibla".equals(type)) {
                durationSec = 0.17;
            } else if ("toggle".equals(type)) {
                durationSec = 0.028;
            } else {
                durationSec = 0.022;
            }

            final int count = Math.max(256, (int) (sampleRate * durationSec));
            final short[] pcm = new short[count];

            if ("tasbih".equals(type) || "tasbih_bead".equals(type)) {
                // Authentic physical wooden/agate Tasbih bead click ("tok")
                double p1 = 0.0;
                double p2 = 0.0;
                for (int i = 0; i < count; i++) {
                    double sec = (double) i / sampleRate;
                    double f1 = 490.0 - 110.0 * Math.min(1.0, sec / 0.02);
                    double f2 = 1240.0 - 260.0 * Math.min(1.0, sec / 0.015);
                    p1 += (2.0 * Math.PI * f1) / sampleRate;
                    p2 += (2.0 * Math.PI * f2) / sampleRate;
                    double envBody = Math.exp(-sec * 82.0);
                    double envClick = Math.exp(-sec * 420.0);
                    double attack = Math.min(1.0, i / 18.0);
                    double wave = (0.72 * Math.sin(p1) * envBody)
                            + (0.38 * Math.sin(p2) * envClick)
                            + (0.14 * Math.sin(p1 * 2.0) * envClick);
                    double sample = wave * attack * 0.44;
                    pcm[i] = (short) Math.max(-32767, Math.min(32767, (int) (sample * 32767.0)));
                }
            } else if ("complete".equals(type) || "victory".equals(type) || "tasbih_complete".equals(type)) {
                // Warm 3-note serene harmonic chime (C5 -> E5 -> G5)
                final double[] notes = new double[]{523.25, 659.25, 783.99};
                for (int i = 0; i < count; i++) {
                    double sec = (double) i / sampleRate;
                    double mix = 0.0;
                    for (int n = 0; n < notes.length; n++) {
                        double start = n * 0.055;
                        if (sec >= start) {
                            double dt = sec - start;
                            double env = Math.min(1.0, dt / 0.008) * Math.exp(-dt * 12.5);
                            double w = Math.sin(2.0 * Math.PI * notes[n] * dt)
                                    + 0.25 * Math.sin(4.0 * Math.PI * notes[n] * dt);
                            mix += w * env * 0.22;
                        }
                    }
                    pcm[i] = (short) Math.max(-32767, Math.min(32767, (int) (mix * 32767.0)));
                }
            } else if ("qibla".equals(type)) {
                for (int i = 0; i < count; i++) {
                    double sec = (double) i / sampleRate;
                    double env = Math.min(1.0, sec / 0.006) * Math.exp(-sec * 18.0);
                    double wave = 0.7 * Math.sin(2.0 * Math.PI * 880.0 * sec)
                            + 0.3 * Math.sin(2.0 * Math.PI * 1320.0 * sec);
                    double sample = wave * env * 0.30;
                    pcm[i] = (short) Math.max(-32767, Math.min(32767, (int) (sample * 32767.0)));
                }
            } else if ("toggle".equals(type)) {
                double phase = 0.0;
                for (int i = 0; i < count; i++) {
                    double t = (double) i / count;
                    double sec = (double) i / sampleRate;
                    double freq = 620.0 + 260.0 * t;
                    phase += (2.0 * Math.PI * freq) / sampleRate;
                    double env = Math.min(1.0, i / 16.0) * Math.exp(-sec * 120.0);
                    double sample = (Math.sin(phase) + 0.18 * Math.sin(phase * 2.0)) * env * 0.26;
                    pcm[i] = (short) Math.max(-32767, Math.min(32767, (int) (sample * 32767.0)));
                }
            } else {
                // Refined physical platform click (crisp tactile warm tap, not a synthetic beep)
                double phase = 0.0;
                for (int i = 0; i < count; i++) {
                    double t = (double) i / count;
                    double sec = (double) i / sampleRate;
                    double freq = 610.0 - 290.0 * t;
                    phase += (2.0 * Math.PI * freq) / sampleRate;
                    double env = Math.min(1.0, i / 14.0) * Math.exp(-sec * 155.0);
                    double wave = 0.80 * Math.sin(phase) + 0.24 * Math.sin(phase * 2.4);
                    double sample = wave * env * 0.30;
                    pcm[i] = (short) Math.max(-32767, Math.min(32767, (int) (sample * 32767.0)));
                }
            }

            final int minBuf = AudioTrack.getMinBufferSize(
                    sampleRate,
                    AudioFormat.CHANNEL_OUT_MONO,
                    AudioFormat.ENCODING_PCM_16BIT
            );
            final int bufBytes = Math.max(minBuf, pcm.length * 2);

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                track = new AudioTrack.Builder()
                        .setAudioAttributes(new AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                                .build())
                        .setAudioFormat(new AudioFormat.Builder()
                                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                                .setSampleRate(sampleRate)
                                .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                                .build())
                        .setBufferSizeInBytes(bufBytes)
                        .setTransferMode(AudioTrack.MODE_STATIC)
                        .build();
            } else {
                track = new AudioTrack(
                        android.media.AudioManager.STREAM_SYSTEM,
                        sampleRate,
                        AudioFormat.CHANNEL_OUT_MONO,
                        AudioFormat.ENCODING_PCM_16BIT,
                        bufBytes,
                        AudioTrack.MODE_STATIC
                );
            }

            if (track.getState() == AudioTrack.STATE_INITIALIZED) {
                track.write(pcm, 0, pcm.length);
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                    track.setVolume(soundVolume);
                }
                track.play();
                Thread.sleep((long) (durationSec * 1000.0) + 18L);
            }
        } catch (Throwable ignored) {
        } finally {
            if (track != null) {
                try {
                    track.stop();
                } catch (Throwable ignored) {
                }
                try {
                    track.release();
                } catch (Throwable ignored) {
                }
            }
        }
    }

    public boolean triggerHapticPattern(String pattern) {
        try {
            Vibrator vibrator = getVibrator();
            if (vibrator == null || !vibrator.hasVibrator()) {
                return false;
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                if ("tasbih_complete".equals(pattern)) {
                    vibrator.vibrate(VibrationEffect.createWaveform(
                            new long[]{0, 45, 70, 80}, new int[]{0, 180, 0, 240}, -1));
                } else if ("taqwa_shield".equals(pattern)) {
                    vibrator.vibrate(VibrationEffect.createWaveform(
                            new long[]{0, 60, 80, 60, 80, 110}, new int[]{0, 200, 0, 220, 0, 255}, -1));
                } else if ("victory".equals(pattern)) {
                    vibrator.vibrate(VibrationEffect.createWaveform(
                            new long[]{0, 50, 60, 95}, new int[]{0, 190, 0, 255}, -1));
                } else {
                    vibrator.vibrate(VibrationEffect.createOneShot(18, 120));
                }
            } else {
                vibrator.vibrate("tasbih_tick".equals(pattern) ? 18 : 65);
            }
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    private Vibrator getVibrator() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                VibratorManager vm = (VibratorManager) activity.getSystemService(Context.VIBRATOR_MANAGER_SERVICE);
                return vm != null ? vm.getDefaultVibrator() : null;
            }
            return (Vibrator) activity.getSystemService(Context.VIBRATOR_SERVICE);
        } catch (Throwable ignored) {
            return null;
        }
    }

    public boolean setScreenSecure(boolean enabled) {
        this.screenSecureEnabled = enabled;
        try {
            activity.runOnUiThread(() -> {
                if (activity.getWindow() == null) return;
                if (enabled) {
                    activity.getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE);
                } else {
                    activity.getWindow().clearFlags(WindowManager.LayoutParams.FLAG_SECURE);
                }
            });
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    public double computeQiblaBearing(double latDeg, double lonDeg) {
        updateDeclination(latDeg, lonDeg);
        double lat1 = Math.toRadians(latDeg);
        double lat2 = Math.toRadians(KAABA_LAT);
        double dLon = Math.toRadians(KAABA_LON - lonDeg);
        double y = Math.sin(dLon);
        double x = Math.cos(lat1) * Math.tan(lat2) - Math.sin(lat1) * Math.cos(dLon);
        double bearing = Math.toDegrees(Math.atan2(y, x));
        return (bearing + 360.0) % 360.0;
    }

    public void startCompass(CompassListener listener) {
        this.compassListener = listener;
        this.lastRotationVectorMs = 0L;
        this.lastGeoRotMs = 0L;
        this.lastAccelMagMs = 0L;
        this.hasSmoothedInit = false;
        this.hasGravity = false;
        this.hasMagnetic = false;
        if (sensorManager == null) {
            return;
        }
        try {
            sensorManager.unregisterListener(this);
            // Register full sensor fusion chain at SENSOR_DELAY_GAME for instant, silky 60fps auto-tracking
            if (rotationSensor != null) {
                sensorManager.registerListener(this, rotationSensor, SensorManager.SENSOR_DELAY_GAME);
            }
            if (geomagneticRotationSensor != null) {
                sensorManager.registerListener(this, geomagneticRotationSensor, SensorManager.SENSOR_DELAY_GAME);
            }
            if (gravitySensor != null) {
                sensorManager.registerListener(this, gravitySensor, SensorManager.SENSOR_DELAY_GAME);
            } else if (accelerometer != null) {
                sensorManager.registerListener(this, accelerometer, SensorManager.SENSOR_DELAY_GAME);
            }
            if (magnetometer != null) {
                sensorManager.registerListener(this, magnetometer, SensorManager.SENSOR_DELAY_GAME);
            } else if (magnetometerUncal != null) {
                sensorManager.registerListener(this, magnetometerUncal, SensorManager.SENSOR_DELAY_GAME);
            }
            if (legacyOrientationSensor != null) {
                sensorManager.registerListener(this, legacyOrientationSensor, SensorManager.SENSOR_DELAY_GAME);
            }
        } catch (Throwable ignored) {
        }
    }

    public void stopCompass() {
        try {
            if (sensorManager != null) {
                sensorManager.unregisterListener(this);
            }
        } catch (Throwable ignored) {
        }
    }

    public void shutdown() {
        stopCompass();
        this.compassListener = null;
        try {
            soundExecutor.shutdownNow();
        } catch (Throwable ignored) {
        }
    }

    private float extractTiltCompensatedAzimuth(float[] rMatrix) {
        float[] useMat = rMatrix;
        try {
            // If phone is tilted upright (>45 deg pitch), remap Z to Y so compass stays rock-steady in hand!
            SensorManager.getOrientation(rMatrix, orientAngles);
            float pitchDeg = (float) Math.toDegrees(orientAngles[1]);
            int axisX = SensorManager.AXIS_X;
            int axisY = Math.abs(pitchDeg) > 45f ? SensorManager.AXIS_Z : SensorManager.AXIS_Y;

            int rotation = Surface.ROTATION_0;
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R && activity.getDisplay() != null) {
                    rotation = activity.getDisplay().getRotation();
                } else if (activity.getWindowManager() != null && activity.getWindowManager().getDefaultDisplay() != null) {
                    rotation = activity.getWindowManager().getDefaultDisplay().getRotation();
                }
            } catch (Throwable ignored) {
            }

            if (rotation == Surface.ROTATION_90) {
                int tmp = axisX;
                axisX = axisY;
                axisY = tmp | 0x80;
            } else if (rotation == Surface.ROTATION_270) {
                int tmp = axisX;
                axisX = axisY | 0x80;
                axisY = tmp;
            } else if (rotation == Surface.ROTATION_180) {
                axisX = axisX | 0x80;
                axisY = axisY | 0x80;
            }

            if (SensorManager.remapCoordinateSystem(rMatrix, axisX, axisY, remappedMat)) {
                useMat = remappedMat;
            }
            SensorManager.getOrientation(useMat, orientAngles);
        } catch (Throwable ignored) {
        }
        float magneticAzimuth = (float) ((Math.toDegrees(orientAngles[0]) + 360.0) % 360.0);
        // Apply True North geomagnetic declination
        return (magneticAzimuth + magneticDeclinationDeg + 360.0f) % 360.0f;
    }

    @SuppressWarnings("deprecation")
    @Override
    public void onSensorChanged(SensorEvent event) {
        if (event == null || event.sensor == null || event.values == null) {
            return;
        }
        CompassListener listener = this.compassListener;
        if (listener == null) {
            return;
        }
        final long now = SystemClock.uptimeMillis();
        try {
            int type = event.sensor.getType();
            if (type == Sensor.TYPE_ROTATION_VECTOR && event.values.length >= 3) {
                float[] truncated = event.values.length > 4
                        ? new float[]{event.values[0], event.values[1], event.values[2], event.values[3]}
                        : event.values;
                SensorManager.getRotationMatrixFromVector(rotMat, truncated);
                float azimuth = extractTiltCompensatedAzimuth(rotMat);
                if (!Float.isNaN(azimuth) && !Float.isInfinite(azimuth)) {
                    lastRotationVectorMs = now;
                    activeSensorName = "rotation_vector";
                    emitSmoothed(azimuth, listener);
                }
            } else if (type == Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR && event.values.length >= 3) {
                if (now - lastRotationVectorMs < 1800L) return;
                float[] truncated = event.values.length > 4
                        ? new float[]{event.values[0], event.values[1], event.values[2], event.values[3]}
                        : event.values;
                SensorManager.getRotationMatrixFromVector(rotMat, truncated);
                float azimuth = extractTiltCompensatedAzimuth(rotMat);
                if (!Float.isNaN(azimuth) && !Float.isInfinite(azimuth)) {
                    lastGeoRotMs = now;
                    activeSensorName = "geomagnetic_rotation";
                    emitSmoothed(azimuth, listener);
                }
            } else if ((type == Sensor.TYPE_GRAVITY || type == Sensor.TYPE_ACCELEROMETER) && event.values.length >= 3) {
                final float alpha = type == Sensor.TYPE_GRAVITY ? 0.55f : 0.82f;
                gravity[0] = alpha * gravity[0] + (1 - alpha) * event.values[0];
                gravity[1] = alpha * gravity[1] + (1 - alpha) * event.values[1];
                gravity[2] = alpha * gravity[2] + (1 - alpha) * event.values[2];
                hasGravity = true;
                if (now - lastRotationVectorMs >= 1800L && now - lastGeoRotMs >= 1800L) {
                    tryComputeAccelMagAzimuth(listener, now);
                }
            } else if ((type == Sensor.TYPE_MAGNETIC_FIELD || type == Sensor.TYPE_MAGNETIC_FIELD_UNCALIBRATED) && event.values.length >= 3) {
                final float alpha = 0.78f;
                geomagnetic[0] = alpha * geomagnetic[0] + (1 - alpha) * event.values[0];
                geomagnetic[1] = alpha * geomagnetic[1] + (1 - alpha) * event.values[1];
                geomagnetic[2] = alpha * geomagnetic[2] + (1 - alpha) * event.values[2];
                hasMagnetic = true;
                if (now - lastRotationVectorMs >= 1800L && now - lastGeoRotMs >= 1800L) {
                    tryComputeAccelMagAzimuth(listener, now);
                }
            } else if (type == Sensor.TYPE_ORIENTATION && event.values.length >= 1) {
                if (now - lastRotationVectorMs < 1800L || now - lastGeoRotMs < 1800L || now - lastAccelMagMs < 1800L) {
                    return;
                }
                float raw = (event.values[0] + magneticDeclinationDeg + 360.0f) % 360.0f;
                if (!Float.isNaN(raw) && !Float.isInfinite(raw)) {
                    activeSensorName = "orientation_hal";
                    emitSmoothed(raw, listener);
                }
            }
        } catch (Throwable ignored) {
        }
    }

    private void tryComputeAccelMagAzimuth(CompassListener listener, long now) {
        if (!hasGravity || !hasMagnetic) return;
        float[] iMat = new float[9];
        if (SensorManager.getRotationMatrix(rotMat, iMat, gravity, geomagnetic)) {
            float azimuth = extractTiltCompensatedAzimuth(rotMat);
            if (!Float.isNaN(azimuth) && !Float.isInfinite(azimuth)) {
                lastAccelMagMs = now;
                activeSensorName = "accel_mag_fused";
                emitSmoothed(azimuth, listener);
            }
        }
    }

    private void emitSmoothed(float rawAzimuth, CompassListener listener) {
        if (!hasSmoothedInit) {
            smoothedAzimuth = rawAzimuth;
            hasSmoothedInit = true;
        } else {
            float diff = ((rawAzimuth - smoothedAzimuth + 540f) % 360f) - 180f;
            float factor = Math.abs(diff) > 25f ? 0.36f : 0.18f;
            smoothedAzimuth = (smoothedAzimuth + diff * factor + 360f) % 360f;
        }
        listener.onAzimuthChanged(smoothedAzimuth);
    }

    @Override
    public void onAccuracyChanged(Sensor sensor, int accuracy) {
        if (sensor != null && (sensor.getType() == Sensor.TYPE_MAGNETIC_FIELD
                || sensor.getType() == Sensor.TYPE_ROTATION_VECTOR
                || sensor.getType() == Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR)) {
            this.lastAccuracy = accuracy;
        }
    }

    public Map<String, Object> getCompassDiagnostics() {
        Map<String, Object> map = new HashMap<>();
        boolean hasMag = magnetometer != null || magnetometerUncal != null || rotationSensor != null || geomagneticRotationSensor != null || legacyOrientationSensor != null;
        map.put("hasHardwareCompass", hasMag);
        map.put("activeSensor", activeSensorName);
        map.put("accuracy", lastAccuracy);
        map.put("declinationDeg", magneticDeclinationDeg);
        return map;
    }

    private void ensureNotificationChannel() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                NotificationManager nm = (NotificationManager) activity.getSystemService(Context.NOTIFICATION_SERVICE);
                if (nm != null) {
                    NotificationChannel ch = new NotificationChannel(
                            NAMAZ_CHANNEL_ID,
                            "Qalbe Salim Namaz & Zikr Reminders",
                            NotificationManager.IMPORTANCE_HIGH
                    );
                    ch.setDescription("100% offline daily prayer, zikr and Jumuah reminders");
                    ch.enableVibration(true);
                    nm.createNotificationChannel(ch);
                }
            }
        } catch (Throwable ignored) {
        }
    }

    public boolean requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= 33) {
            if (activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS)
                    != PackageManager.PERMISSION_GRANTED) {
                activity.runOnUiThread(() -> {
                    try {
                        activity.requestPermissions(
                                new String[]{Manifest.permission.POST_NOTIFICATIONS},
                                REQ_POST_NOTIFICATIONS
                        );
                    } catch (Throwable ignored) {
                    }
                });
                return false;
            }
        }
        return true;
    }

    public boolean showLocalNotification(String title, String body) {
        try {
            ensureNotificationChannel();
            if (!requestNotificationPermissionIfNeeded()) {
                return false;
            }
            NotificationManager nm = (NotificationManager) activity.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return false;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && !nm.areNotificationsEnabled()) {
                return false;
            }
            Intent openIntent = new Intent(activity, MainActivity.class);
            openIntent.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            int flags = PendingIntent.FLAG_UPDATE_CURRENT;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                flags |= PendingIntent.FLAG_IMMUTABLE;
            }
            PendingIntent pi = PendingIntent.getActivity(activity, 1001, openIntent, flags);

            Notification.Builder builder = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
                    ? new Notification.Builder(activity, NAMAZ_CHANNEL_ID)
                    : new Notification.Builder(activity);
            String t = title != null ? title : "ক্বালবে সালীম";
            String b = body != null ? body : "প্রশান্ত হৃদয়ের রিমাইন্ডার";
            builder.setSmallIcon(R.mipmap.ic_launcher)
                    .setContentTitle(t)
                    .setContentText(b)
                    .setContentIntent(pi)
                    .setAutoCancel(true);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.JELLY_BEAN) {
                builder.setStyle(new Notification.BigTextStyle().bigText(b));
            }
            nm.notify((int) (System.currentTimeMillis() % 100000), builder.build());
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    public boolean scheduleDailyReminder(int id, int hour, int minute, String title, String body) {
        try {
            ensureNotificationChannel();
            requestNotificationPermissionIfNeeded();
            AlarmManager am = (AlarmManager) activity.getSystemService(Context.ALARM_SERVICE);
            if (am == null) return false;
            Intent intent = new Intent(activity, QalbeReminderReceiver.class);
            intent.putExtra(QalbeReminderReceiver.EXTRA_ID, id);
            intent.putExtra(QalbeReminderReceiver.EXTRA_TITLE, title);
            intent.putExtra(QalbeReminderReceiver.EXTRA_BODY, body);
            int flags = PendingIntent.FLAG_UPDATE_CURRENT;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                flags |= PendingIntent.FLAG_IMMUTABLE;
            }
            PendingIntent pi = PendingIntent.getBroadcast(activity, id, intent, flags);
            Calendar cal = Calendar.getInstance();
            cal.set(Calendar.HOUR_OF_DAY, hour);
            cal.set(Calendar.MINUTE, minute);
            cal.set(Calendar.SECOND, 0);
            cal.set(Calendar.MILLISECOND, 0);
            if (cal.getTimeInMillis() <= System.currentTimeMillis()) {
                cal.add(Calendar.DAY_OF_YEAR, 1);
            }
            am.setInexactRepeating(AlarmManager.RTC_WAKEUP, cal.getTimeInMillis(), AlarmManager.INTERVAL_DAY, pi);
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    public boolean cancelReminder(int id) {
        try {
            AlarmManager am = (AlarmManager) activity.getSystemService(Context.ALARM_SERVICE);
            if (am == null) return false;
            Intent intent = new Intent(activity, QalbeReminderReceiver.class);
            int flags = PendingIntent.FLAG_UPDATE_CURRENT;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                flags |= PendingIntent.FLAG_IMMUTABLE;
            }
            PendingIntent pi = PendingIntent.getBroadcast(activity, id, intent, flags);
            am.cancel(pi);
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    public Map<String, Object> getEngineInfo() {
        Map<String, Object> info = new HashMap<>();
        info.put("engine", "QalbeNativeEngine-Java");
        info.put("version", "3.5.0 QS");
        info.put("sdkInt", Build.VERSION.SDK_INT);
        info.put("hasCompassSensor", rotationSensor != null
                || geomagneticRotationSensor != null
                || magnetometer != null
                || magnetometerUncal != null
                || legacyOrientationSensor != null);
        info.put("screenSecure", screenSecureEnabled);
        info.put("soundEnabled", soundEnabled);
        return info;
    }
}
