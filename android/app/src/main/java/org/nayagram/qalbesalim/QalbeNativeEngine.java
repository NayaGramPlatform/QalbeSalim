package org.nayagram.qalbesalim;

import android.app.Activity;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.content.Context;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.os.Build;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.os.VibratorManager;
import android.view.WindowManager;

import java.util.HashMap;
import java.util.Map;

public class QalbeNativeEngine implements SensorEventListener {

    private static final double KAABA_LAT = 21.422487;
    private static final double KAABA_LON = 39.826206;
    private static final String NAMAZ_CHANNEL_ID = "qalbe_salim_namaz_v1";

    private final Activity activity;
    private final SensorManager sensorManager;
    private Sensor rotationSensor;
    private Sensor accelerometer;
    private Sensor magnetometer;

    private final float[] gravity = new float[3];
    private final float[] geomagnetic = new float[3];
    private boolean hasGravity = false;
    private boolean hasMagnetic = false;
    private boolean screenSecureEnabled = false;
    private float smoothedAzimuth = 0f;

    public interface CompassListener {
        void onAzimuthChanged(double degrees);
    }

    private CompassListener compassListener;

    public QalbeNativeEngine(Activity activity) {
        this.activity = activity;
        this.sensorManager = (SensorManager) activity.getSystemService(Context.SENSOR_SERVICE);
        if (sensorManager != null) {
            this.rotationSensor = sensorManager.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR);
            this.accelerometer = sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER);
            this.magnetometer = sensorManager.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD);
        }
        ensureNotificationChannel();
    }

    public boolean triggerHapticPattern(String patternName) {
        Vibrator vibrator = resolveVibrator();
        if (vibrator == null || !vibrator.hasVibrator()) {
            return false;
        }
        long[] timings;
        int[] amplitudes;
        switch (patternName == null ? "" : patternName) {
            case "taqwa_shield":
                timings = new long[]{0, 85, 55, 120, 55, 95};
                amplitudes = new int[]{0, 220, 0, 255, 0, 190};
                break;
            case "tasbih_complete":
                timings = new long[]{0, 70, 45, 110};
                amplitudes = new int[]{0, 180, 0, 240};
                break;
            case "victory":
                timings = new long[]{0, 70, 50, 70, 50, 160};
                amplitudes = new int[]{0, 180, 0, 210, 0, 255};
                break;
            case "tasbih_tick":
            default:
                timings = new long[]{0, 24};
                amplitudes = new int[]{0, 145};
                break;
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            VibrationEffect effect = VibrationEffect.createWaveform(timings, amplitudes, -1);
            vibrator.vibrate(effect);
        } else {
            //noinspection deprecation
            vibrator.vibrate(timings, -1);
        }
        return true;
    }

    private Vibrator resolveVibrator() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            VibratorManager vm = (VibratorManager) activity.getSystemService(Context.VIBRATOR_MANAGER_SERVICE);
            return vm != null ? vm.getDefaultVibrator() : null;
        }
        //noinspection deprecation
        return (Vibrator) activity.getSystemService(Context.VIBRATOR_SERVICE);
    }

    public boolean setScreenSecure(final boolean enabled) {
        screenSecureEnabled = enabled;
        activity.runOnUiThread(() -> {
            if (enabled) {
                activity.getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE);
            } else {
                activity.getWindow().clearFlags(WindowManager.LayoutParams.FLAG_SECURE);
            }
        });
        return screenSecureEnabled;
    }

    public double calculateQiblaBearing(double latitude, double longitude) {
        double lat1 = Math.toRadians(latitude);
        double lat2 = Math.toRadians(KAABA_LAT);
        double dLon = Math.toRadians(KAABA_LON - longitude);

        double y = Math.sin(dLon);
        double x = Math.cos(lat1) * Math.tan(lat2) - Math.sin(lat1) * Math.cos(dLon);
        double bearing = Math.toDegrees(Math.atan2(y, x));
        return (bearing + 360.0) % 360.0;
    }

    public boolean startCompass(CompassListener listener) {
        this.compassListener = listener;
        if (sensorManager == null) {
            return false;
        }
        if (rotationSensor != null) {
            return sensorManager.registerListener(this, rotationSensor, SensorManager.SENSOR_DELAY_UI);
        }
        if (accelerometer != null && magnetometer != null) {
            boolean a = sensorManager.registerListener(this, accelerometer, SensorManager.SENSOR_DELAY_UI);
            boolean m = sensorManager.registerListener(this, magnetometer, SensorManager.SENSOR_DELAY_UI);
            return a && m;
        }
        return false;
    }

    public void stopCompass() {
        this.compassListener = null;
        if (sensorManager != null) {
            sensorManager.unregisterListener(this);
        }
    }

    @Override
    public void onSensorChanged(SensorEvent event) {
        if (compassListener == null) return;
        float azimuthDeg = Float.NaN;

        if (event.sensor.getType() == Sensor.TYPE_ROTATION_VECTOR) {
            float[] rMat = new float[9];
            float[] orientation = new float[3];
            SensorManager.getRotationMatrixFromVector(rMat, event.values);
            SensorManager.getOrientation(rMat, orientation);
            azimuthDeg = (float) ((Math.toDegrees(orientation[0]) + 360.0) % 360.0);
        } else if (event.sensor.getType() == Sensor.TYPE_ACCELEROMETER) {
            System.arraycopy(event.values, 0, gravity, 0, 3);
            hasGravity = true;
        } else if (event.sensor.getType() == Sensor.TYPE_MAGNETIC_FIELD) {
            System.arraycopy(event.values, 0, geomagnetic, 0, 3);
            hasMagnetic = true;
        }

        if (Float.isNaN(azimuthDeg) && hasGravity && hasMagnetic) {
            float[] rMat = new float[9];
            float[] iMat = new float[9];
            if (SensorManager.getRotationMatrix(rMat, iMat, gravity, geomagnetic)) {
                float[] orientation = new float[3];
                SensorManager.getOrientation(rMat, orientation);
                azimuthDeg = (float) ((Math.toDegrees(orientation[0]) + 360.0) % 360.0);
            }
        }

        if (!Float.isNaN(azimuthDeg)) {
            float diff = ((azimuthDeg - smoothedAzimuth + 540f) % 360f) - 180f;
            smoothedAzimuth = (smoothedAzimuth + 0.18f * diff + 360f) % 360f;
            compassListener.onAzimuthChanged(smoothedAzimuth);
        }
    }

    @Override
    public void onAccuracyChanged(Sensor sensor, int accuracy) {
    }

    private void ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationManager nm = (NotificationManager) activity.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm != null) {
                NotificationChannel channel = new NotificationChannel(
                        NAMAZ_CHANNEL_ID,
                        "Qalbe Salim Namaz & Zikr",
                        NotificationManager.IMPORTANCE_HIGH
                );
                channel.setDescription("Offline 5-Waqt Namaz & Spiritual Reminders");
                nm.createNotificationChannel(channel);
            }
        }
    }

    public boolean showLocalNotification(String title, String body) {
        try {
            NotificationManager nm = (NotificationManager) activity.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return false;
            Notification.Builder builder = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
                    ? new Notification.Builder(activity, NAMAZ_CHANNEL_ID)
                    : new Notification.Builder(activity);
            builder.setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
                    .setContentTitle(title != null ? title : "Qalbe Salim")
                    .setContentText(body != null ? body : "Peaceful heart reminder")
                    .setAutoCancel(true);
            nm.notify((int) (System.currentTimeMillis() % 100000), builder.build());
            return true;
        } catch (SecurityException ignored) {
            return false;
        }
    }

    public Map<String, Object> getEngineInfo() {
        Map<String, Object> info = new HashMap<>();
        info.put("engine", "QalbeNativeEngine-Java");
        info.put("version", "2.0.0");
        info.put("sdkInt", Build.VERSION.SDK_INT);
        info.put("hasCompassSensor", rotationSensor != null || (accelerometer != null && magnetometer != null));
        info.put("screenSecure", screenSecureEnabled);
        return info;
    }
}
