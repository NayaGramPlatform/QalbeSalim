package org.nayagram.qalbesalim;

import android.Manifest;
import android.location.Location;
import android.location.LocationManager;
import android.net.Uri;
import android.os.PowerManager;
import android.provider.Settings;
import android.app.Activity;
import android.app.AlarmManager;
import android.app.LocaleManager;
import android.app.Notification;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.os.LocaleList;
import androidx.core.app.NotificationCompat;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.res.AssetFileDescriptor;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import android.content.pm.PackageManager;
import android.hardware.GeomagneticField;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.media.AudioAttributes;
import android.media.AudioFormat;
import android.media.AudioManager;
import android.media.AudioTrack;
import android.media.MediaPlayer;
import android.media.SoundPool;
import java.io.File;
import java.io.FileOutputStream;
import java.util.concurrent.ConcurrentHashMap;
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
    private static final int REQ_COARSE_LOCATION = 1043;

    private final Activity activity;
    private final SensorManager sensorManager;
    private final ExecutorService soundExecutor = Executors.newSingleThreadExecutor();
    private MediaPlayer notifPreviewPlayer;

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
    private volatile float soundVolume = 0.90f;
    private volatile SoundPool soundPool;
    private final Map<String, Integer> soundIds = new ConcurrentHashMap<>();
    private final Map<Integer, Boolean> loadedSounds = new ConcurrentHashMap<>();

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
        initSoundPoolAsync();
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

    private void initSoundPoolAsync() {
        soundExecutor.execute(() -> {
            try {
                AudioAttributes attrs = new AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build();
                SoundPool sp = new SoundPool.Builder()
                        .setMaxStreams(6)
                        .setAudioAttributes(attrs)
                        .build();
                sp.setOnLoadCompleteListener((pool, sampleId, status) -> {
                    if (status == 0) {
                        loadedSounds.put(sampleId, true);
                    }
                });
                File dir = new File(activity.getCacheDir(), "qalbe_sfx_v3");
                if (!dir.exists()) {
                    //noinspection ResultOfMethodCallIgnored
                    dir.mkdirs();
                }
                String[] keys = new String[]{"tasbih_bead", "tasbih_complete", "qibla", "toggle", "click"};
                for (String key : keys) {
                    File wav = new File(dir, key + ".wav");
                    if (!wav.exists() || wav.length() < 256L) {
                        short[] pcm = synthesizePcm(key, 44100);
                        writeWavFile(wav, pcm, 44100);
                    }
                    int sid = sp.load(wav.getAbsolutePath(), 1);
                    if (sid > 0) {
                        soundIds.put(key, sid);
                    }
                }
                try {
                    int s1 = sp.load(activity, R.raw.qalbe_notif_prayer, 1);
                    if (s1 > 0) soundIds.put("notif_prayer", s1);
                    int s2 = sp.load(activity, R.raw.qalbe_notif_pre_prayer, 1);
                    if (s2 > 0) soundIds.put("notif_pre_prayer", s2);
                    int s3 = sp.load(activity, R.raw.qalbe_notif_worship, 1);
                    if (s3 > 0) soundIds.put("notif_worship", s3);
                } catch (Throwable ignored) {
                }
                soundPool = sp;
            } catch (Throwable ignored) {
            }
        });
    }

    private String normalizeSoundKey(String type) {
        if ("tasbih".equals(type) || "tasbih_bead".equals(type)) return "tasbih_bead";
        if ("complete".equals(type) || "victory".equals(type) || "tasbih_complete".equals(type)) return "tasbih_complete";
        if ("qibla".equals(type)) return "qibla";
        if ("toggle".equals(type)) return "toggle";
        if ("notif_prayer".equals(type) || "notif_pre_prayer".equals(type) || "notif_worship".equals(type)) {
            return type;
        }
        return "click";
    }

    private void playRawWavViaAudioTrack(int resId) {
        AudioTrack track = null;
        InputStream in = null;
        try {
            in = activity.getResources().openRawResource(resId);
            ByteArrayOutputStream bos = new ByteArrayOutputStream();
            byte[] buf = new byte[4096];
            int n;
            while ((n = in.read(buf)) != -1) {
                bos.write(buf, 0, n);
            }
            byte[] wav = bos.toByteArray();
            if (wav.length <= 44) return;
            int pcmLen = wav.length - 44;
            int sampleRate = 44100;
            if (wav.length >= 28) {
                int parsedRate = (wav[24] & 0xFF)
                        | ((wav[25] & 0xFF) << 8)
                        | ((wav[26] & 0xFF) << 16)
                        | ((wav[27] & 0xFF) << 24);
                if (parsedRate >= 8000 && parsedRate <= 96000) sampleRate = parsedRate;
            }
            int minBuf = AudioTrack.getMinBufferSize(
                    sampleRate, AudioFormat.CHANNEL_OUT_MONO, AudioFormat.ENCODING_PCM_16BIT);
            int bufBytes = Math.max(minBuf, pcmLen);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                track = new AudioTrack.Builder()
                        .setAudioAttributes(new AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_MEDIA)
                                .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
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
                //noinspection deprecation
                track = new AudioTrack(
                        AudioManager.STREAM_MUSIC, sampleRate,
                        AudioFormat.CHANNEL_OUT_MONO, AudioFormat.ENCODING_PCM_16BIT,
                        bufBytes, AudioTrack.MODE_STATIC);
            }
            if (track.getState() == AudioTrack.STATE_INITIALIZED) {
                track.write(wav, 44, pcmLen);
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                    track.setVolume(1.0f);
                }
                track.play();
                long waitMs = Math.max(500L, (long) ((pcmLen / (double) (sampleRate * 2)) * 1000.0) + 300L);
                Thread.sleep(waitMs);
            }
        } catch (Throwable ignored) {
        } finally {
            if (in != null) { try { in.close(); } catch (Throwable ignored) {} }
            if (track != null) {
                try { track.stop(); } catch (Throwable ignored) {}
                try { track.release(); } catch (Throwable ignored) {}
            }
        }
    }

    private synchronized boolean playNotificationChimePreview(String key) {
        int resId = R.raw.qalbe_notif_prayer;
        if ("notif_pre_prayer".equals(key)) resId = R.raw.qalbe_notif_pre_prayer;
        else if ("notif_worship".equals(key)) resId = R.raw.qalbe_notif_worship;
        final int targetResId = resId;

        if (notifPreviewPlayer != null) {
            try {
                if (notifPreviewPlayer.isPlaying()) notifPreviewPlayer.stop();
                notifPreviewPlayer.release();
            } catch (Throwable ignored) {}
            notifPreviewPlayer = null;
        }

        AssetFileDescriptor afd = null;
        MediaPlayer mp = null;
        try {
            mp = new MediaPlayer();
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                mp.setAudioAttributes(new AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build());
            } else {
                //noinspection deprecation
                mp.setAudioStreamType(AudioManager.STREAM_MUSIC);
            }
            afd = activity.getResources().openRawResourceFd(targetResId);
            if (afd != null) {
                mp.setDataSource(afd.getFileDescriptor(), afd.getStartOffset(), afd.getLength());
            } else {
                mp.setDataSource(activity.getApplicationContext(),
                        Uri.parse("android.resource://" + activity.getPackageName() + "/" + targetResId));
            }
            mp.setVolume(1.0f, 1.0f);
            final MediaPlayer playerRef = mp;
            mp.setOnCompletionListener(player -> {
                try { player.release(); } catch (Throwable ignored) {}
                synchronized (QalbeNativeEngine.this) {
                    if (notifPreviewPlayer == player) notifPreviewPlayer = null;
                }
            });
            mp.setOnErrorListener((player, what, extra) -> {
                try { player.release(); } catch (Throwable ignored) {}
                synchronized (QalbeNativeEngine.this) {
                    if (notifPreviewPlayer == player) notifPreviewPlayer = null;
                }
                soundExecutor.execute(() -> playRawWavViaAudioTrack(targetResId));
                return true;
            });
            mp.prepare();
            notifPreviewPlayer = playerRef;
            mp.start();
            return true;
        } catch (Throwable ignored) {
            if (mp != null) {
                try { mp.release(); } catch (Throwable ignored2) {}
            }
            soundExecutor.execute(() -> playRawWavViaAudioTrack(targetResId));
            return true;
        } finally {
            if (afd != null) {
                try { afd.close(); } catch (Throwable ignored) {}
            }
        }
    }

    public boolean playSound(String type) {
        final String key = normalizeSoundKey(type == null ? "click" : type);
        final boolean isNotifPreview = key.startsWith("notif_");
        if (isNotifPreview) {
            if (playNotificationChimePreview(key)) {
                return true;
            }
        }
        if (!soundEnabled && !isNotifPreview) {
            return false;
        }
        final float vol = Math.max(0.15f, Math.min(0.85f, soundVolume));
        try {
            SoundPool sp = soundPool;
            Integer sid = soundIds.get(key);
            if (sp != null && sid != null && Boolean.TRUE.equals(loadedSounds.get(sid))) {
                int streamId = sp.play(sid, vol, vol, 1, 0, 1.0f);
                if (streamId != 0) {
                    return true;
                }
            }
        } catch (Throwable ignored) {
        }
        try {
            soundExecutor.execute(() -> playProceduralToneFallback(key, vol));
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    private short[] synthesizePcm(String key, int sampleRate) {
        final double durationSec;
        if ("tasbih_bead".equals(key)) {
            durationSec = 0.078;
        } else if ("tasbih_complete".equals(key)) {
            durationSec = 0.42;
        } else if ("qibla".equals(key)) {
            durationSec = 0.22;
        } else if ("toggle".equals(key)) {
            durationSec = 0.042;
        } else {
            durationSec = 0.036;
        }
        final int count = Math.max(512, (int) (sampleRate * durationSec));
        final short[] pcm = new short[count];

        if ("tasbih_bead".equals(key)) {
            // Warm, resonant physical wooden/agate Tasbih bead click ("tok"), clearly audible on all speakers
            double p1 = 0.0;
            double p2 = 0.0;
            double p3 = 0.0;
            for (int i = 0; i < count; i++) {
                double sec = (double) i / sampleRate;
                double f1 = 560.0 - 140.0 * Math.min(1.0, sec / 0.025);
                double f2 = 1480.0 - 340.0 * Math.min(1.0, sec / 0.018);
                double f3 = 2650.0 - 500.0 * Math.min(1.0, sec / 0.010);
                p1 += (2.0 * Math.PI * f1) / sampleRate;
                p2 += (2.0 * Math.PI * f2) / sampleRate;
                p3 += (2.0 * Math.PI * f3) / sampleRate;
                double envBody = Math.exp(-sec * 52.0);
                double envClick = Math.exp(-sec * 210.0);
                double envSnap = Math.exp(-sec * 420.0);
                double attack = Math.min(1.0, i / 20.0);
                double wave = (0.72 * Math.sin(p1) * envBody)
                        + (0.48 * Math.sin(p2) * envClick)
                        + (0.28 * Math.sin(p3) * envSnap);
                double sample = Math.max(-1.0, Math.min(1.0, wave * attack * 0.65));
                pcm[i] = (short) (sample * 32767.0);
            }
        } else if ("tasbih_complete".equals(key)) {
            // Serene 3-note Islamic harmonic chime (C5 -> E5 -> G5)
            final double[] notes = new double[]{523.25, 659.25, 783.99};
            for (int i = 0; i < count; i++) {
                double sec = (double) i / sampleRate;
                double mix = 0.0;
                for (int n = 0; n < notes.length; n++) {
                    double start = n * 0.068;
                    if (sec >= start) {
                        double dt = sec - start;
                        double env = Math.min(1.0, dt / 0.008) * Math.exp(-dt * 9.5);
                        double w = Math.sin(2.0 * Math.PI * notes[n] * dt)
                                + 0.30 * Math.sin(4.0 * Math.PI * notes[n] * dt);
                        mix += w * env * 0.44;
                    }
                }
                double sample = Math.max(-1.0, Math.min(1.0, mix));
                pcm[i] = (short) (sample * 32767.0);
            }
        } else if ("qibla".equals(key)) {
            for (int i = 0; i < count; i++) {
                double sec = (double) i / sampleRate;
                double env = Math.min(1.0, sec / 0.006) * Math.exp(-sec * 14.0);
                double wave = 0.72 * Math.sin(2.0 * Math.PI * 880.0 * sec)
                        + 0.32 * Math.sin(2.0 * Math.PI * 1320.0 * sec);
                double sample = Math.max(-1.0, Math.min(1.0, wave * env * 0.65));
                pcm[i] = (short) (sample * 32767.0);
            }
        } else if ("toggle".equals(key)) {
            double phase = 0.0;
            for (int i = 0; i < count; i++) {
                double t = (double) i / count;
                double sec = (double) i / sampleRate;
                double freq = 660.0 + 280.0 * t;
                phase += (2.0 * Math.PI * freq) / sampleRate;
                double env = Math.min(1.0, i / 18.0) * Math.exp(-sec * 85.0);
                double sample = Math.max(-1.0, Math.min(1.0, (Math.sin(phase) + 0.16 * Math.sin(phase * 2.0)) * env * 0.36));
                pcm[i] = (short) (sample * 32767.0);
            }
        } else {
            // Crisp tactile physical tap
            double phase = 0.0;
            for (int i = 0; i < count; i++) {
                double t = (double) i / count;
                double sec = (double) i / sampleRate;
                double freq = 680.0 - 260.0 * t;
                phase += (2.0 * Math.PI * freq) / sampleRate;
                double env = Math.min(1.0, i / 16.0) * Math.exp(-sec * 105.0);
                double wave = 0.80 * Math.sin(phase) + 0.28 * Math.sin(phase * 2.3);
                double sample = Math.max(-1.0, Math.min(1.0, wave * env * 0.36));
                pcm[i] = (short) (sample * 32767.0);
            }
        }
        return pcm;
    }

    private void writeWavFile(File file, short[] pcm, int sampleRate) throws Exception {
        int dataLen = pcm.length * 2;
        int totalLen = 36 + dataLen;
        byte[] header = new byte[44];
        header[0] = 'R'; header[1] = 'I'; header[2] = 'F'; header[3] = 'F';
        header[4] = (byte) (totalLen & 0xff);
        header[5] = (byte) ((totalLen >> 8) & 0xff);
        header[6] = (byte) ((totalLen >> 16) & 0xff);
        header[7] = (byte) ((totalLen >> 24) & 0xff);
        header[8] = 'W'; header[9] = 'A'; header[10] = 'V'; header[11] = 'E';
        header[12] = 'f'; header[13] = 'm'; header[14] = 't'; header[15] = ' ';
        header[16] = 16; header[17] = 0; header[18] = 0; header[19] = 0;
        header[20] = 1; header[21] = 0; // PCM
        header[22] = 1; header[23] = 0; // Mono
        header[24] = (byte) (sampleRate & 0xff);
        header[25] = (byte) ((sampleRate >> 8) & 0xff);
        header[26] = (byte) ((sampleRate >> 16) & 0xff);
        header[27] = (byte) ((sampleRate >> 24) & 0xff);
        int byteRate = sampleRate * 2;
        header[28] = (byte) (byteRate & 0xff);
        header[29] = (byte) ((byteRate >> 8) & 0xff);
        header[30] = (byte) ((byteRate >> 16) & 0xff);
        header[31] = (byte) ((byteRate >> 24) & 0xff);
        header[32] = 2; header[33] = 0; // block align
        header[34] = 16; header[35] = 0; // 16-bit
        header[36] = 'd'; header[37] = 'a'; header[38] = 't'; header[39] = 'a';
        header[40] = (byte) (dataLen & 0xff);
        header[41] = (byte) ((dataLen >> 8) & 0xff);
        header[42] = (byte) ((dataLen >> 16) & 0xff);
        header[43] = (byte) ((dataLen >> 24) & 0xff);

        byte[] body = new byte[dataLen];
        for (int i = 0; i < pcm.length; i++) {
            short s = pcm[i];
            body[i * 2] = (byte) (s & 0xff);
            body[i * 2 + 1] = (byte) ((s >> 8) & 0xff);
        }
        try (FileOutputStream fos = new FileOutputStream(file)) {
            fos.write(header);
            fos.write(body);
            fos.flush();
        }
    }

    private void playProceduralToneFallback(String key, float vol) {
        AudioTrack track = null;
        try {
            final int sampleRate = 44100;
            final short[] core = synthesizePcm(key, sampleRate);
            // Append 180ms trailing silence so AudioFlinger drains completely before stop()
            final int pad = (int) (sampleRate * 0.18);
            final short[] pcm = new short[core.length + pad];
            System.arraycopy(core, 0, pcm, 0, core.length);

            final int minBuf = AudioTrack.getMinBufferSize(
                    sampleRate,
                    AudioFormat.CHANNEL_OUT_MONO,
                    AudioFormat.ENCODING_PCM_16BIT
            );
            final int bufBytes = Math.max(minBuf, pcm.length * 2);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                track = new AudioTrack.Builder()
                        .setAudioAttributes(new AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_MEDIA)
                                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                                .build())
                        .setAudioFormat(new AudioFormat.Builder()
                                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                                .setSampleRate(sampleRate)
                                .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                                .build())
                        .setBufferSizeInBytes(bufBytes)
                        .setTransferMode(AudioTrack.MODE_STREAM)
                        .build();
            } else {
                //noinspection deprecation
                track = new AudioTrack(
                        AudioManager.STREAM_MUSIC,
                        sampleRate,
                        AudioFormat.CHANNEL_OUT_MONO,
                        AudioFormat.ENCODING_PCM_16BIT,
                        bufBytes,
                        AudioTrack.MODE_STREAM
                );
            }
            if (track.getState() == AudioTrack.STATE_INITIALIZED) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                    track.setVolume(vol);
                }
                track.play();
                track.write(pcm, 0, pcm.length);
                Thread.sleep((long) ((pcm.length * 1000L) / sampleRate) + 40L);
            }
        } catch (Throwable ignored) {
        } finally {
            if (track != null) {
                try { track.stop(); } catch (Throwable ignored) {}
                try { track.release(); } catch (Throwable ignored) {}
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
            SoundPool sp = soundPool;
            soundPool = null;
            if (sp != null) {
                sp.release();
            }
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
                    QalbeReminderReceiver.ensureChannels(activity, nm);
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

    public boolean setAppLocale(String bcp47) {
        try {
            if (Build.VERSION.SDK_INT >= 33 && bcp47 != null && !bcp47.trim().isEmpty()) {
                LocaleManager lm = (LocaleManager) activity.getSystemService(Context.LOCALE_SERVICE);
                if (lm != null) {
                    lm.setApplicationLocales(LocaleList.forLanguageTags(bcp47.trim()));
                    return true;
                }
            }
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    public boolean showLocalNotification(String title, String body, String route) {
        return showLocalNotification(title, body, route, null);
    }

    public boolean showLocalNotification(String title, String body, String route, String channelId) {
        try {
            ensureNotificationChannel();
            if (!requestNotificationPermissionIfNeeded()) {
                return false;
            }
            NotificationManager nm = (NotificationManager) activity.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return false;
            QalbeReminderReceiver.ensureChannels(activity, nm);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && !nm.areNotificationsEnabled()) {
                return false;
            }

            long nowMs = System.currentTimeMillis();
            int notifId = (int) (nowMs % 100000);
            String t = (title != null && !title.isEmpty()) ? title : "Qalbe Salim";
            String b = (body != null && !body.isEmpty()) ? body : "Peaceful Heart Reminder";
            String r = (route != null && !route.isEmpty()) ? route : "reminder_detail";
            String dateStamp = QalbeReminderReceiver.formatTimestamp(nowMs);
            String richBody = dateStamp.isEmpty() ? b : (dateStamp + "\n" + b);

            Intent openIntent = new Intent(activity, MainActivity.class);
            openIntent.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP | Intent.FLAG_ACTIVITY_SINGLE_TOP);
            openIntent.putExtra(QalbeReminderReceiver.EXTRA_ID, notifId);
            openIntent.putExtra(QalbeReminderReceiver.EXTRA_TITLE, t);
            openIntent.putExtra(QalbeReminderReceiver.EXTRA_BODY, b);
            openIntent.putExtra(QalbeReminderReceiver.EXTRA_TIME_MS, nowMs);
            openIntent.putExtra(QalbeReminderReceiver.EXTRA_ROUTE, r);

            int flags = PendingIntent.FLAG_UPDATE_CURRENT;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                flags |= PendingIntent.FLAG_IMMUTABLE;
            }
            PendingIntent pi = PendingIntent.getActivity(activity, notifId + 20000, openIntent, flags);

            Bitmap largeIcon = null;
            try {
                largeIcon = BitmapFactory.decodeResource(activity.getResources(), R.mipmap.ic_launcher);
            } catch (Throwable ignored) {
            }

            String resolvedCh = NAMAZ_CHANNEL_ID;
            int resolvedColor = 0xFF059669;
            if (QalbeReminderReceiver.CHANNEL_PRE_PRAYER.equals(channelId)
                    || "qalbe_salim_pre_prayer_v2".equals(channelId)
                    || "qalbe_salim_pre_prayer_v3".equals(channelId)
                    || "qalbe_salim_pre_prayer_v4".equals(channelId)
                    || "pre_prayer".equals(channelId)) {
                resolvedCh = QalbeReminderReceiver.CHANNEL_PRE_PRAYER;
                resolvedColor = 0xFF0891B2;
            } else if (QalbeReminderReceiver.CHANNEL_DAILY_WORSHIP.equals(channelId)
                    || "qalbe_salim_worship_v2".equals(channelId)
                    || "qalbe_salim_worship_v3".equals(channelId)
                    || "qalbe_salim_worship_v4".equals(channelId)
                    || "worship".equals(channelId)) {
                resolvedCh = QalbeReminderReceiver.CHANNEL_DAILY_WORSHIP;
                resolvedColor = 0xFF7C3AED;
            }
            NotificationCompat.Builder builder = new NotificationCompat.Builder(activity, resolvedCh)
                    .setSmallIcon(R.drawable.ic_stat_qalbe_salim)
                    .setColor(resolvedColor)
                    .setContentTitle(t)
                    .setContentText(b)
                    .setSubText(dateStamp)
                    .setWhen(nowMs)
                    .setShowWhen(true)
                    .setContentIntent(pi)
                    .setAutoCancel(true)
                    .setPriority(NotificationCompat.PRIORITY_HIGH)
                    .setCategory(NotificationCompat.CATEGORY_REMINDER)
                    .setStyle(new NotificationCompat.BigTextStyle().bigText(richBody));
            if (largeIcon != null) {
                builder.setLargeIcon(largeIcon);
            }
            nm.notify(notifId, builder.build());
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    public boolean scheduleDailyReminder(int id, int hour, int minute, String title, String body, String route) {
        return scheduleDailyReminder(id, hour, minute, title, body, route, null, null, "full_azan", 0);
    }

    public boolean scheduleDailyReminder(
            int id,
            int hour,
            int minute,
            String title,
            String body,
            String route,
            String azanPath,
            String channelId
    ) {
        return scheduleDailyReminder(id, hour, minute, title, body, route, azanPath, channelId, "full_azan", 0);
    }

    public boolean scheduleDailyReminder(
            int id,
            int hour,
            int minute,
            String title,
            String body,
            String route,
            String azanPath,
            String channelId,
            String mode,
            int dayOfWeek
    ) {
        try {
            ensureNotificationChannel();
            NotificationManager nm = (NotificationManager) activity.getSystemService(Context.NOTIFICATION_SERVICE);
            QalbeReminderReceiver.ensureChannels(activity, nm);
            requestNotificationPermissionIfNeeded();
            AlarmManager am = (AlarmManager) activity.getSystemService(Context.ALARM_SERVICE);
            if (am == null) return false;

            String safeMode = (mode == null || mode.isEmpty()) ? "full_azan" : mode;
            String safeChannel = (channelId == null || channelId.isEmpty()) ? QalbeReminderReceiver.CHANNEL_ID : channelId;
            String safeRoute = (route == null || route.isEmpty()) ? "reminder_detail" : route;

            Intent intent = new Intent(activity, QalbeReminderReceiver.class);
            intent.putExtra(QalbeReminderReceiver.EXTRA_ID, id);
            intent.putExtra(QalbeReminderReceiver.EXTRA_TITLE, title);
            intent.putExtra(QalbeReminderReceiver.EXTRA_BODY, body);
            intent.putExtra(QalbeReminderReceiver.EXTRA_ROUTE, safeRoute);
            if (azanPath != null && !azanPath.isEmpty()) {
                intent.putExtra(QalbeReminderReceiver.EXTRA_AZAN_PATH, azanPath);
            }
            intent.putExtra(QalbeReminderReceiver.EXTRA_CHANNEL, safeChannel);
            intent.putExtra(QalbeReminderReceiver.EXTRA_MODE, safeMode);
            intent.putExtra(QalbeReminderReceiver.EXTRA_DAY_OF_WEEK, dayOfWeek);

            QalbeBootReceiver.scheduleExactDaily(
                    activity, id, hour, minute, intent, safeMode, false
            );
            QalbeBootReceiver.persistAlarm(
                    activity, id, hour, minute, title, body, safeRoute,
                    azanPath, safeChannel, safeMode, dayOfWeek
            );
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    public boolean cancelReminder(int id) {
        try {
            QalbeBootReceiver.removePersistedAlarm(activity, id);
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

    public Map<String, Object> detectCoarseLocation() {
        Map<String, Object> res = new HashMap<>();
        try {
            boolean granted = true;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                granted = activity.checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION)
                        == PackageManager.PERMISSION_GRANTED;
            }
            if (!granted) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    activity.requestPermissions(
                            new String[]{Manifest.permission.ACCESS_COARSE_LOCATION},
                            REQ_COARSE_LOCATION
                    );
                }
                res.put("granted", false);
                res.put("requested", true);
                res.put("found", false);
                return res;
            }
            LocationManager lm = (LocationManager) activity.getSystemService(Context.LOCATION_SERVICE);
            Location best = null;
            if (lm != null) {
                String[] providers = new String[]{LocationManager.NETWORK_PROVIDER, LocationManager.PASSIVE_PROVIDER};
                for (String prov : providers) {
                    try {
                        if (lm.isProviderEnabled(prov)) {
                            Location loc = lm.getLastKnownLocation(prov);
                            if (loc != null && (best == null || loc.getTime() > best.getTime())) {
                                best = loc;
                            }
                        }
                    } catch (SecurityException | IllegalArgumentException ignored) {
                    }
                }
                if (best == null) {
                    try {
                        for (String prov : lm.getProviders(true)) {
                            Location loc = lm.getLastKnownLocation(prov);
                            if (loc != null && (best == null || loc.getTime() > best.getTime())) {
                                best = loc;
                            }
                        }
                    } catch (SecurityException ignored) {
                    }
                }
            }
            res.put("granted", true);
            res.put("requested", false);
            if (best != null) {
                res.put("found", true);
                res.put("lat", best.getLatitude());
                res.put("lon", best.getLongitude());
            } else {
                res.put("found", false);
            }
        } catch (Throwable t) {
            res.put("granted", false);
            res.put("found", false);
        }
        return res;
    }

    public Map<String, Object> getDeviceReliabilityInfo() {
        Map<String, Object> info = new HashMap<>();
        info.put("sdkInt", Build.VERSION.SDK_INT);
        info.put("manufacturer", Build.MANUFACTURER != null ? Build.MANUFACTURER : "Android");
        info.put("model", Build.MODEL != null ? Build.MODEL : "Device");
        boolean notifEnabled = true;
        try {
            NotificationManager nm = (NotificationManager) activity.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                notifEnabled = nm.areNotificationsEnabled();
            }
            if (notifEnabled && Build.VERSION.SDK_INT >= 33) {
                notifEnabled = activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS)
                        == PackageManager.PERMISSION_GRANTED;
            }
        } catch (Throwable ignored) {
        }
        boolean ignoringBattery = true;
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PowerManager pm = (PowerManager) activity.getSystemService(Context.POWER_SERVICE);
                if (pm != null) {
                    ignoringBattery = pm.isIgnoringBatteryOptimizations(activity.getPackageName());
                }
            }
        } catch (Throwable ignored) {
        }
        info.put("notificationsEnabled", notifEnabled);
        info.put("ignoringBatteryOpt", ignoringBattery);
        info.put("activeAlarms", QalbeBootReceiver.getPersistedAlarmCount(activity));
        return info;
    }

    public boolean openBatteryOptimizationSettings() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Intent i = new Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS);
                i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                activity.startActivity(i);
                return true;
            }
        } catch (Throwable ignored) {
        }
        try {
            Intent fallback = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS);
            fallback.setData(Uri.fromParts("package", activity.getPackageName(), null));
            fallback.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            activity.startActivity(fallback);
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    public boolean openAppNotificationSettings() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Intent i = new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS);
                i.putExtra(Settings.EXTRA_APP_PACKAGE, activity.getPackageName());
                i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                activity.startActivity(i);
                return true;
            }
        } catch (Throwable ignored) {
        }
        try {
            Intent fallback = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS);
            fallback.setData(Uri.fromParts("package", activity.getPackageName(), null));
            fallback.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            activity.startActivity(fallback);
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    public boolean openExternalUrl(String url) {
        if (url == null || url.trim().isEmpty()) return false;
        String clean = url.trim();
        try {
            Intent i = new Intent(Intent.ACTION_VIEW, Uri.parse(clean));
            i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            activity.startActivity(i);
            return true;
        } catch (Throwable firstErr) {
            // Fallback for market:// links when Play Store app isn't installed
            if (clean.startsWith("market://details?id=")) {
                try {
                    String pkg = clean.substring("market://details?id=".length());
                    Intent web = new Intent(Intent.ACTION_VIEW,
                            Uri.parse("https://play.google.com/store/apps/details?id=" + pkg));
                    web.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                    activity.startActivity(web);
                    return true;
                } catch (Throwable ignored) {
                }
            }
            return false;
        }
    }

    public boolean sharePlainText(String text, String subject) {
        if (text == null || text.trim().isEmpty()) return false;
        try {
            Intent sendIntent = new Intent(Intent.ACTION_SEND);
            sendIntent.setType("text/plain");
            if (subject != null && !subject.trim().isEmpty()) {
                sendIntent.putExtra(Intent.EXTRA_SUBJECT, subject.trim());
            }
            sendIntent.putExtra(Intent.EXTRA_TEXT, text);
            Intent chooser = Intent.createChooser(sendIntent, subject != null ? subject : "Share");
            chooser.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            activity.startActivity(chooser);
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }

    public Map<String, Object> getEngineInfo() {
        Map<String, Object> info = new HashMap<>();
        info.put("engine", "QalbeNativeEngine-Java");
        info.put("version", "3.4.24 QS");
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
