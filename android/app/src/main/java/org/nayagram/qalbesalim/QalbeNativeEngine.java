package org.nayagram.qalbesalim;

import android.Manifest;
import android.app.Activity;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.content.Context;
import android.content.pm.PackageManager;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.media.AudioAttributes;
import android.media.AudioFormat;
import android.media.AudioTrack;
import android.os.Build;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.os.VibratorManager;
import android.view.SoundEffectConstants;
import android.view.View;
import android.view.WindowManager;

import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public final class QalbeNativeEngine implements SensorEventListener {
    private static final double KAABA_LAT = 21.422487;
    private static final double KAABA_LON = 39.826206;
    private static final String NAMAZ_CHANNEL_ID = "qalbe_salim_namaz_channel";
    private static final int REQ_POST_NOTIFICATIONS = 1042;

    private final Activity activity;
    private final SensorManager sensorManager;
    private final ExecutorService soundExecutor = Executors.newSingleThreadExecutor();

    private Sensor rotationSensor;
    private Sensor geomagneticRotationSensor;
    private Sensor accelerometer;
    private Sensor magnetometer;

    private final float[] gravity = new float[3];
    private final float[] geomagnetic = new float[3];
    private boolean hasGravity = false;
    private boolean hasMagnetic = false;
    private boolean hasRotationVectorData = false;
    private boolean hasSmoothedInit = false;
    private float smoothedAzimuth = 0f;

    private boolean screenSecureEnabled = false;
    private volatile boolean soundEnabled = true;

    public interface CompassListener {
        void onAzimuthChanged(double degrees);
    }

    private volatile CompassListener compassListener;

    public QalbeNativeEngine(Activity activity) {
        this.activity = activity;
        SensorManager sm = null;
        try {
            sm = (SensorManager) activity.getSystemService(Context.SENSOR_SERVICE);
            if (sm != null) {
                this.rotationSensor = sm.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR);
                this.geomagneticRotationSensor = sm.getDefaultSensor(Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR);
                this.accelerometer = sm.getDefaultSensor(Sensor.TYPE_ACCELEROMETER);
                this.magnetometer = sm.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD);
            }
        } catch (Throwable ignored) {
        }
        this.sensorManager = sm;
        ensureNotificationChannel();
    }

    public void setSoundEnabled(boolean enabled) {
        this.soundEnabled = enabled;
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
            final int sampleRate = 22050;
            final double durationSec;
            final double fStart;
            final double fEnd;
            final double secondFreq;
            final double gain;

            switch (type) {
                case "tasbih":
                    durationSec = 0.048;
                    fStart = 640.0;
                    fEnd = 380.0;
                    secondFreq = 0.0;
                    gain = 0.36;
                    break;
                case "complete":
                    durationSec = 0.22;
                    fStart = 587.33;
                    fEnd = 880.0;
                    secondFreq = 1174.66;
                    gain = 0.34;
                    break;
                case "qibla":
                    durationSec = 0.16;
                    fStart = 784.0;
                    fEnd = 1046.5;
                    secondFreq = 0.0;
                    gain = 0.32;
                    break;
                case "toggle":
                    durationSec = 0.04;
                    fStart = 520.0;
                    fEnd = 680.0;
                    secondFreq = 0.0;
                    gain = 0.28;
                    break;
                case "click":
                default:
                    durationSec = 0.032;
                    fStart = 720.0;
                    fEnd = 460.0;
                    secondFreq = 0.0;
                    gain = 0.28;
                    break;
            }

            int numSamples = Math.max(256, (int) (sampleRate * durationSec));
            short[] buffer = new short[numSamples];
            double phase = 0.0;
            double phase2 = 0.0;
            int splitSample = (int) (numSamples * 0.45);

            for (int i = 0; i < numSamples; i++) {
                double t = (double) i / (double) numSamples;
                double env = Math.min(1.0, t * 28.0) * Math.exp(-t * (secondFreq > 0 ? 3.2 : 7.5));
                double freq;
                if ("complete".equals(type) || "qibla".equals(type)) {
                    freq = i < splitSample ? fStart : fEnd;
                } else {
                    freq = fStart + (fEnd - fStart) * t;
                }
                phase += (2.0 * Math.PI * freq) / sampleRate;
                double sample = Math.sin(phase);
                if (secondFreq > 0 && i >= splitSample) {
                    phase2 += (2.0 * Math.PI * secondFreq) / sampleRate;
                    sample = (sample * 0.65) + (Math.sin(phase2) * 0.35);
                }
                double val = sample * env * gain;
                buffer[i] = (short) Math.max(-32767, Math.min(32767, (int) (val * 32767.0)));
            }

            int byteSize = numSamples * 2;
            int minBuf = AudioTrack.getMinBufferSize(
                    sampleRate,
                    AudioFormat.CHANNEL_OUT_MONO,
                    AudioFormat.ENCODING_PCM_16BIT
            );
            int bufSize = Math.max(byteSize, Math.max(minBuf, 1024));

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                AudioAttributes attrs = new AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build();
                AudioFormat fmt = new AudioFormat.Builder()
                        .setSampleRate(sampleRate)
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                        .build();
                track = new AudioTrack.Builder()
                        .setAudioAttributes(attrs)
                        .setAudioFormat(fmt)
                        .setBufferSizeInBytes(bufSize)
                        .setTransferMode(AudioTrack.MODE_STATIC)
                        .build();
            } else {
                //noinspection deprecation
                track = new AudioTrack(
                        android.media.AudioManager.STREAM_SYSTEM,
                        sampleRate,
                        AudioFormat.CHANNEL_OUT_MONO,
                        AudioFormat.ENCODING_PCM_16BIT,
                        bufSize,
                        AudioTrack.MODE_STATIC
                );
            }

            track.write(buffer, 0, numSamples);
            track.play();
            Thread.sleep((long) (durationSec * 1000.0) + 18L);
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

    public boolean triggerHapticPattern(String patternName) {
        try {
            Vibrator vibrator = resolveVibrator();
            if (vibrator == null || !vibrator.hasVibrator()) {
                return false;
            }
            long[] timings;
            int[] amplitudes;
            long fallbackMs;
            switch (patternName == null ? "" : patternName) {
                case "taqwa_shield":
                    timings = new long[]{0, 80, 55, 110, 55, 90};
                    amplitudes = new int[]{0, 210, 0, 255, 0, 185};
                    fallbackMs = 95;
                    break;
                case "tasbih_complete":
                    timings = new long[]{0, 65, 45, 100};
                    amplitudes = new int[]{0, 180, 0, 235};
                    fallbackMs = 75;
                    break;
                case "victory":
                    timings = new long[]{0, 65, 50, 65, 50, 145};
                    amplitudes = new int[]{0, 180, 0, 210, 0, 255};
                    fallbackMs = 110;
                    break;
                case "tasbih_tick":
                default:
                    timings = new long[]{0, 22};
                    amplitudes = new int[]{0, 145};
                    fallbackMs = 22;
                    break;
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                if (vibrator.hasAmplitudeControl()) {
                    vibrator.vibrate(VibrationEffect.createWaveform(timings, amplitudes, -1));
                } else {
                    vibrator.vibrate(VibrationEffect.createOneShot(fallbackMs, VibrationEffect.DEFAULT_AMPLITUDE));
                }
            } else {
                //noinspection deprecation
                vibrator.vibrate(fallbackMs);
            }
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    private Vibrator resolveVibrator() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                VibratorManager vm = (VibratorManager) activity.getSystemService(Context.VIBRATOR_MANAGER_SERVICE);
                return vm != null ? vm.getDefaultVibrator() : null;
            }
            //noinspection deprecation
            return (Vibrator) activity.getSystemService(Context.VIBRATOR_SERVICE);
        } catch (Throwable ignored) {
            return null;
        }
    }

    public boolean setScreenSecure(boolean enabled) {
        try {
            screenSecureEnabled = enabled;
            activity.runOnUiThread(() -> {
                try {
                    if (activity.getWindow() == null) return;
                    if (enabled) {
                        activity.getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE);
                    } else {
                        activity.getWindow().clearFlags(WindowManager.LayoutParams.FLAG_SECURE);
                    }
                } catch (Throwable ignored) {
                }
            });
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    public double computeQiblaBearing(double latDeg, double lonDeg) {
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
        this.hasRotationVectorData = false;
        this.hasSmoothedInit = false;
        this.hasGravity = false;
        this.hasMagnetic = false;
        if (sensorManager == null) {
            return;
        }
        try {
            sensorManager.unregisterListener(this);
            if (rotationSensor != null) {
                sensorManager.registerListener(this, rotationSensor, SensorManager.SENSOR_DELAY_UI);
            }
            if (geomagneticRotationSensor != null) {
                sensorManager.registerListener(this, geomagneticRotationSensor, SensorManager.SENSOR_DELAY_UI);
            }
            if (accelerometer != null && magnetometer != null) {
                sensorManager.registerListener(this, accelerometer, SensorManager.SENSOR_DELAY_UI);
                sensorManager.registerListener(this, magnetometer, SensorManager.SENSOR_DELAY_UI);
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

    @Override
    public void onSensorChanged(SensorEvent event) {
        if (event == null || event.sensor == null || event.values == null) {
            return;
        }
        CompassListener listener = this.compassListener;
        if (listener == null) {
            return;
        }
        try {
            int type = event.sensor.getType();
            if (type == Sensor.TYPE_ROTATION_VECTOR) {
                float[] rMat = new float[9];
                float[] orient = new float[3];
                float[] truncated = event.values.length > 4
                        ? new float[]{event.values[0], event.values[1], event.values[2], event.values[3]}
                        : event.values;
                SensorManager.getRotationMatrixFromVector(rMat, truncated);
                SensorManager.getOrientation(rMat, orient);
                float azimuth = (float) ((Math.toDegrees(orient[0]) + 360.0) % 360.0);
                if (!Float.isNaN(azimuth) && !Float.isInfinite(azimuth)) {
                    hasRotationVectorData = true;
                    emitSmoothed(azimuth, listener);
                }
            } else if (type == Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR) {
                if (hasRotationVectorData) return;
                float[] rMat = new float[9];
                float[] orient = new float[3];
                float[] truncated = event.values.length > 4
                        ? new float[]{event.values[0], event.values[1], event.values[2], event.values[3]}
                        : event.values;
                SensorManager.getRotationMatrixFromVector(rMat, truncated);
                SensorManager.getOrientation(rMat, orient);
                float azimuth = (float) ((Math.toDegrees(orient[0]) + 360.0) % 360.0);
                if (!Float.isNaN(azimuth) && !Float.isInfinite(azimuth)) {
                    emitSmoothed(azimuth, listener);
                }
            } else if (type == Sensor.TYPE_ACCELEROMETER && event.values.length >= 3) {
                final float alpha = 0.8f;
                gravity[0] = alpha * gravity[0] + (1 - alpha) * event.values[0];
                gravity[1] = alpha * gravity[1] + (1 - alpha) * event.values[1];
                gravity[2] = alpha * gravity[2] + (1 - alpha) * event.values[2];
                hasGravity = true;
                if (!hasRotationVectorData) {
                    tryComputeAccelMagAzimuth(listener);
                }
            } else if (type == Sensor.TYPE_MAGNETIC_FIELD && event.values.length >= 3) {
                final float alpha = 0.8f;
                geomagnetic[0] = alpha * geomagnetic[0] + (1 - alpha) * event.values[0];
                geomagnetic[1] = alpha * geomagnetic[1] + (1 - alpha) * event.values[1];
                geomagnetic[2] = alpha * geomagnetic[2] + (1 - alpha) * event.values[2];
                hasMagnetic = true;
                if (!hasRotationVectorData) {
                    tryComputeAccelMagAzimuth(listener);
                }
            }
        } catch (Throwable ignored) {
        }
    }

    private void tryComputeAccelMagAzimuth(CompassListener listener) {
        if (!hasGravity || !hasMagnetic) return;
        float[] rMat = new float[9];
        float[] iMat = new float[9];
        if (SensorManager.getRotationMatrix(rMat, iMat, gravity, geomagnetic)) {
            float[] orient = new float[3];
            SensorManager.getOrientation(rMat, orient);
            float azimuth = (float) ((Math.toDegrees(orient[0]) + 360.0) % 360.0);
            if (!Float.isNaN(azimuth) && !Float.isInfinite(azimuth)) {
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
            smoothedAzimuth = (smoothedAzimuth + diff * 0.22f + 360f) % 360f;
        }
        listener.onAzimuthChanged(smoothedAzimuth);
    }

    @Override
    public void onAccuracyChanged(Sensor sensor, int accuracy) {
    }

    private void ensureNotificationChannel() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                NotificationManager nm = (NotificationManager) activity.getSystemService(Context.NOTIFICATION_SERVICE);
                if (nm != null) {
                    NotificationChannel ch = new NotificationChannel(
                            NAMAZ_CHANNEL_ID,
                            "Qalbe Salim Namaz & Zikr Reminders",
                            NotificationManager.IMPORTANCE_DEFAULT
                    );
                    ch.setDescription("Offline daily prayer and peaceful heart reminders");
                    nm.createNotificationChannel(ch);
                }
            }
        } catch (Throwable ignored) {
        }
    }

    public boolean showLocalNotification(String title, String body) {
        try {
            ensureNotificationChannel();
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
            NotificationManager nm = (NotificationManager) activity.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return false;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && !nm.areNotificationsEnabled()) {
                return false;
            }
            Notification.Builder builder = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
                    ? new Notification.Builder(activity, NAMAZ_CHANNEL_ID)
                    : new Notification.Builder(activity);
            builder.setSmallIcon(R.mipmap.ic_launcher)
                    .setContentTitle(title != null ? title : "ক্বালবে সালীম")
                    .setContentText(body != null ? body : "প্রশান্ত হৃদয়ের রিমাইন্ডার")
                    .setAutoCancel(true);
            nm.notify((int) (System.currentTimeMillis() % 100000), builder.build());
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    public Map<String, Object> getEngineInfo() {
        Map<String, Object> info = new HashMap<>();
        info.put("engine", "QalbeNativeEngine-Java");
        info.put("version", "3.4.5 QS");
        info.put("sdkInt", Build.VERSION.SDK_INT);
        info.put("hasCompassSensor", rotationSensor != null
                || geomagneticRotationSensor != null
                || (accelerometer != null && magnetometer != null));
        info.put("screenSecure", screenSecureEnabled);
        info.put("soundEnabled", soundEnabled);
        return info;
    }
}
