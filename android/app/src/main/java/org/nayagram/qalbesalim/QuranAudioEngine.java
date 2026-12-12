package org.nayagram.qalbesalim;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.media.AudioAttributes;
import android.media.AudioFocusRequest;
import android.media.AudioManager;
import android.media.MediaPlayer;
import android.media.PlaybackParams;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;
import android.net.NetworkInfo;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;

import java.io.BufferedInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicBoolean;

/**
 * Qalbe Salim Native Quran Audio Engine v2 (Dual-CDN + Redirect + MIUI-Safe MediaPlayer).
 * Primary CDN: everyayah.com | Automatic Fallback CDN: cdn.islamic.network (Cloudflare).
 */
public final class QuranAudioEngine {

    public interface AudioEventListener {
        void onEvent(Map<String, Object> event);
    }

    private static final String BASE_URL = "https://everyayah.com/data/";
    private static final String FALLBACK_CDN = "https://cdn.islamic.network/quran/audio/128/";

    private static final Set<String> ALLOWED_RECITERS = new HashSet<>(Arrays.asList(
            "Alafasy_128kbps",
            "Abdul_Basit_Murattal_192kbps",
            "Abdurrahmaan_As-Sudais_192kbps",
            "Husary_128kbps",
            "Minshawy_Murattal_128kbps"
    ));

    private static final Map<String, String> ISLAMIC_NET_MAP = new HashMap<>();
    static {
        ISLAMIC_NET_MAP.put("Alafasy_128kbps", "ar.alafasy");
        ISLAMIC_NET_MAP.put("Abdul_Basit_Murattal_192kbps", "ar.abdulbasitmurattal");
        ISLAMIC_NET_MAP.put("Abdurrahmaan_As-Sudais_192kbps", "ar.abdurrahmaansudais");
        ISLAMIC_NET_MAP.put("Husary_128kbps", "ar.husary");
        ISLAMIC_NET_MAP.put("Minshawy_Murattal_128kbps", "ar.minshawi");
    }

    // 1-indexed cumulative ayah offsets across all 114 Surahs (sum = 6,236)
    private static final int[] SURAH_OFFSETS = new int[]{0, 0, 7, 293, 493, 669, 789, 954, 1160, 1235, 1364, 1473, 1596, 1707, 1750, 1802, 1901, 2029, 2140, 2250, 2348, 2483, 2595, 2673, 2791, 2855, 2932, 3159, 3252, 3340, 3409, 3469, 3503, 3533, 3606, 3660, 3705, 3788, 3970, 4058, 4133, 4218, 4272, 4325, 4414, 4473, 4510, 4545, 4583, 4612, 4630, 4675, 4735, 4784, 4846, 4901, 4979, 5075, 5104, 5126, 5150, 5163, 5177, 5188, 5199, 5217, 5229, 5241, 5271, 5323, 5375, 5419, 5447, 5475, 5495, 5551, 5591, 5622, 5672, 5712, 5758, 5800, 5829, 5848, 5884, 5909, 5931, 5948, 5967, 5993, 6023, 6043, 6058, 6079, 6090, 6098, 6106, 6125, 6130, 6138, 6146, 6157, 6168, 6176, 6179, 6188, 6193, 6197, 6204, 6207, 6213, 6216, 6221, 6225, 6230};

    private final Context appContext;
    private final AudioManager audioManager;
    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private final ExecutorService ioExecutor = Executors.newSingleThreadExecutor();
    private final ExecutorService downloadExecutor = Executors.newSingleThreadExecutor();
    private final AtomicBoolean isDownloadingSurah = new AtomicBoolean(false);
    private final AtomicBoolean cancelDownloadFlag = new AtomicBoolean(false);

    private volatile AudioEventListener listener;
    private volatile MediaPlayer mediaPlayer;
    private AudioFocusRequest focusRequest;
    private boolean noisyReceiverRegistered = false;

    private volatile String currentReciter = "Alafasy_128kbps";
    private volatile int currentSurah = 1;
    private volatile int currentAyah = 1;
    private volatile float currentSpeed = 1.0f;
    private volatile float currentVolume = 1.0f;
    private volatile boolean currentIsOffline = false;
    private volatile long playToken = 0L;

    private final AudioManager.OnAudioFocusChangeListener focusChangeListener = focusChange -> {
        if (focusChange == AudioManager.AUDIOFOCUS_LOSS
                || focusChange == AudioManager.AUDIOFOCUS_LOSS_TRANSIENT) {
            pause();
        } else if (focusChange == AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK) {
            MediaPlayer mp = mediaPlayer;
            if (mp != null) {
                try {
                    mp.setVolume(currentVolume * 0.25f, currentVolume * 0.25f);
                } catch (Throwable ignored) {
                }
            }
        } else if (focusChange == AudioManager.AUDIOFOCUS_GAIN) {
            MediaPlayer mp = mediaPlayer;
            if (mp != null) {
                try {
                    mp.setVolume(currentVolume, currentVolume);
                } catch (Throwable ignored) {
                }
            }
        }
    };

    private final BroadcastReceiver becomingNoisyReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            if (AudioManager.ACTION_AUDIO_BECOMING_NOISY.equals(intent.getAction())) {
                pause();
            }
        }
    };

    private final Runnable progressTicker = new Runnable() {
        @Override
        public void run() {
            MediaPlayer mp = mediaPlayer;
            if (mp != null) {
                try {
                    if (mp.isPlaying()) {
                        emitPlayback("playing", mp.getCurrentPosition(), mp.getDuration(), null);
                        mainHandler.postDelayed(this, 260L);
                    }
                } catch (Throwable ignored) {
                }
            }
        }
    };

    public QuranAudioEngine(Context context) {
        this.appContext = context.getApplicationContext();
        this.audioManager = (AudioManager) appContext.getSystemService(Context.AUDIO_SERVICE);
    }

    public void setEventListener(AudioEventListener listener) {
        this.listener = listener;
    }

    private String sanitizeReciter(String reciterId) {
        if (reciterId != null && ALLOWED_RECITERS.contains(reciterId)) {
            return reciterId;
        }
        return "Alafasy_128kbps";
    }

    private int toGlobalAyahNumber(int surah, int ayah) {
        if (surah < 1 || surah > 114 || ayah < 1) return 1;
        return SURAH_OFFSETS[surah] + ayah;
    }

    private File audioFileFor(String reciterId, int surah, int ayah) {
        File dir = new File(new File(appContext.getFilesDir(), "quran_audio"), sanitizeReciter(reciterId));
        if (!dir.exists()) {
            //noinspection ResultOfMethodCallIgnored
            dir.mkdirs();
        }
        String name = String.format(Locale.US, "%03d%03d.mp3", surah, ayah);
        return new File(dir, name);
    }

    public boolean isAyahCached(String reciterId, int surah, int ayah) {
        File f = audioFileFor(reciterId, surah, ayah);
        return f.exists() && f.length() > 2048L;
    }

    @SuppressWarnings("deprecation")
    public boolean isNetworkAvailable() {
        try {
            ConnectivityManager cm = (ConnectivityManager) appContext.getSystemService(Context.CONNECTIVITY_SERVICE);
            if (cm == null) return true;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Network net = cm.getActiveNetwork();
                if (net == null) return false;
                NetworkCapabilities caps = cm.getNetworkCapabilities(net);
                return caps != null && (
                        caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
                                || caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)
                                || caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)
                                || caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN)
                                || caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET)
                );
            } else {
                NetworkInfo info = cm.getActiveNetworkInfo();
                return info != null && info.isConnected();
            }
        } catch (Throwable ignored) {
            return true;
        }
    }

    private boolean fetchUrlToFile(String initialUrl, File tmp) {
        String currentUrl = initialUrl;
        for (int hop = 0; hop < 4; hop++) {
            HttpURLConnection conn = null;
            try {
                URL url = new URL(currentUrl);
                conn = (HttpURLConnection) url.openConnection();
                conn.setInstanceFollowRedirects(false);
                conn.setConnectTimeout(12000);
                conn.setReadTimeout(22000);
                conn.setRequestProperty("User-Agent", "Mozilla/5.0 (Linux; Android 13) QalbeSalim/3.4.17");
                conn.setRequestProperty("Accept", "audio/mpeg, audio/*;q=0.9, */*;q=0.5");
                conn.connect();
                int code = conn.getResponseCode();
                if (code == HttpURLConnection.HTTP_MOVED_PERM
                        || code == HttpURLConnection.HTTP_MOVED_TEMP
                        || code == HttpURLConnection.HTTP_SEE_OTHER
                        || code == 307
                        || code == 308) {
                    String loc = conn.getHeaderField("Location");
                    if (loc == null || loc.isEmpty()) return false;
                    URL resolved = new URL(url, loc);
                    currentUrl = resolved.toString();
                    continue;
                }
                if (code != HttpURLConnection.HTTP_OK) {
                    return false;
                }
                try (InputStream in = new BufferedInputStream(conn.getInputStream());
                     FileOutputStream out = new FileOutputStream(tmp)) {
                    byte[] buf = new byte[8192];
                    int n;
                    long total = 0L;
                    while ((n = in.read(buf)) != -1) {
                        out.write(buf, 0, n);
                        total += n;
                    }
                    out.flush();
                    if (total < 2048L) {
                        //noinspection ResultOfMethodCallIgnored
                        tmp.delete();
                        return false;
                    }
                }
                return true;
            } catch (Throwable ignored) {
                try {
                    if (tmp.exists()) {
                        //noinspection ResultOfMethodCallIgnored
                        tmp.delete();
                    }
                } catch (Throwable ignored2) {
                }
                return false;
            } finally {
                if (conn != null) {
                    try {
                        conn.disconnect();
                    } catch (Throwable ignored) {
                    }
                }
            }
        }
        return false;
    }

    private boolean downloadAyahFile(String reciterId, int surah, int ayah) {
        String safeReciter = sanitizeReciter(reciterId);
        File target = audioFileFor(safeReciter, surah, ayah);
        if (target.exists() && target.length() > 2048L) {
            return true;
        }
        if (!isNetworkAvailable()) {
            return false;
        }
        File tmp = new File(target.getParentFile(), target.getName() + ".tmp");
        int globalAyah = toGlobalAyahNumber(surah, ayah);
        String islamicNetReciter = ISLAMIC_NET_MAP.get(safeReciter);
        if (islamicNetReciter == null) islamicNetReciter = "ar.alafasy";

        String[] candidateUrls = new String[]{
                BASE_URL + safeReciter + "/" + String.format(Locale.US, "%03d%03d.mp3", surah, ayah),
                FALLBACK_CDN + islamicNetReciter + "/" + globalAyah + ".mp3",
                FALLBACK_CDN + "ar.alafasy/" + globalAyah + ".mp3"
        };

        for (String urlStr : candidateUrls) {
            if (fetchUrlToFile(urlStr, tmp)) {
                if (target.exists()) {
                    //noinspection ResultOfMethodCallIgnored
                    target.delete();
                }
                if (tmp.renameTo(target)) {
                    return true;
                }
            }
        }
        return false;
    }

    public boolean playAyah(String reciterId, int surah, int ayah, float speed, float volume) {
        final String safeReciter = sanitizeReciter(reciterId);
        final float safeSpeed = Math.max(0.5f, Math.min(2.0f, speed));
        final float safeVol = Math.max(0.0f, Math.min(1.0f, volume));
        final long token = ++playToken;

        this.currentReciter = safeReciter;
        this.currentSurah = surah;
        this.currentAyah = ayah;
        this.currentSpeed = safeSpeed;
        this.currentVolume = safeVol;

        stopInternal(false);
        emitPlayback("loading", 0, 0, null);

        ioExecutor.execute(() -> {
            if (token != playToken) return;
            File localFile = audioFileFor(safeReciter, surah, ayah);
            boolean alreadyCached = localFile.exists() && localFile.length() > 2048L;
            if (!alreadyCached) {
                if (!isNetworkAvailable()) {
                    emitPlayback("error", 0, 0, "NO_INTERNET");
                    return;
                }
                boolean ok = downloadAyahFile(safeReciter, surah, ayah);
                if (!ok) {
                    emitPlayback("error", 0, 0, isNetworkAvailable() ? "DOWNLOAD_FAILED" : "NO_INTERNET");
                    return;
                }
            }
            if (token != playToken) return;
            currentIsOffline = alreadyCached;
            mainHandler.post(() -> startMediaPlayer(localFile, token));
        });
        return true;
    }

    private void startMediaPlayer(File file, long token) {
        if (token != playToken) return;
        FileInputStream fis = null;
        try {
            requestAudioFocus();
            registerNoisyReceiver();

            MediaPlayer mp = new MediaPlayer();
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                mp.setAudioAttributes(new AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build());
            } else {
                //noinspection deprecation
                mp.setAudioStreamType(AudioManager.STREAM_MUSIC);
            }

            fis = new FileInputStream(file);
            mp.setDataSource(fis.getFD());
            fis.close();
            fis = null;

            mp.setVolume(currentVolume, currentVolume);
            mp.setOnPreparedListener(player -> {
                if (token != playToken) {
                    try {
                        player.release();
                    } catch (Throwable ignored) {
                    }
                    return;
                }
                try {
                    player.setVolume(currentVolume, currentVolume);
                    player.start();
                    // Only invoke setPlaybackParams if non-1.0 speed (avoids MIUI/Android 10-14 MediaPlayer bug)
                    if (Math.abs(currentSpeed - 1.0f) > 0.01f) {
                        applySpeed(player, currentSpeed);
                    }
                    emitPlayback("playing", 0, player.getDuration(), null);
                    mainHandler.removeCallbacks(progressTicker);
                    mainHandler.postDelayed(progressTicker, 240L);
                } catch (Throwable t) {
                    emitPlayback("error", 0, 0, "PLAYBACK_ERROR");
                }
            });
            mp.setOnCompletionListener(player -> {
                mainHandler.removeCallbacks(progressTicker);
                int dur = 0;
                try {
                    dur = player.getDuration();
                } catch (Throwable ignored) {
                }
                emitPlayback("completed", dur, dur, null);
            });
            mp.setOnErrorListener((player, what, extra) -> {
                mainHandler.removeCallbacks(progressTicker);
                try {
                    if (file.exists()) {
                        //noinspection ResultOfMethodCallIgnored
                        file.delete();
                    }
                } catch (Throwable ignored) {
                }
                emitPlayback("error", 0, 0, "PLAYBACK_ERROR");
                return true;
            });
            mediaPlayer = mp;
            mp.prepareAsync();
        } catch (Throwable t) {
            if (fis != null) {
                try {
                    fis.close();
                } catch (Throwable ignored) {
                }
            }
            try {
                if (file.exists()) {
                    //noinspection ResultOfMethodCallIgnored
                    file.delete();
                }
            } catch (Throwable ignored) {
            }
            emitPlayback("error", 0, 0, "PLAYBACK_ERROR");
        }
    }

    private void applySpeed(MediaPlayer mp, float speed) {
        if (mp == null) return;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                PlaybackParams params = mp.getPlaybackParams();
                params.setSpeed(Math.max(0.5f, Math.min(2.0f, speed)));
                mp.setPlaybackParams(params);
            } catch (Throwable ignored) {
            }
        }
    }

    public boolean pause() {
        mainHandler.removeCallbacks(progressTicker);
        MediaPlayer mp = mediaPlayer;
        if (mp != null) {
            try {
                if (mp.isPlaying()) {
                    mp.pause();
                    emitPlayback("paused", mp.getCurrentPosition(), mp.getDuration(), null);
                    return true;
                }
            } catch (Throwable ignored) {
            }
        }
        return false;
    }

    public boolean resume() {
        MediaPlayer mp = mediaPlayer;
        if (mp != null) {
            try {
                if (!mp.isPlaying()) {
                    requestAudioFocus();
                    mp.setVolume(currentVolume, currentVolume);
                    mp.start();
                    if (Math.abs(currentSpeed - 1.0f) > 0.01f) {
                        applySpeed(mp, currentSpeed);
                    }
                    emitPlayback("playing", mp.getCurrentPosition(), mp.getDuration(), null);
                    mainHandler.removeCallbacks(progressTicker);
                    mainHandler.postDelayed(progressTicker, 240L);
                    return true;
                }
            } catch (Throwable ignored) {
            }
        }
        return false;
    }

    public boolean seekTo(int positionMs) {
        MediaPlayer mp = mediaPlayer;
        if (mp != null) {
            try {
                int dur = mp.getDuration();
                int clamped = Math.max(0, Math.min(dur, positionMs));
                mp.seekTo(clamped);
                emitPlayback(mp.isPlaying() ? "playing" : "paused", clamped, dur, null);
                return true;
            } catch (Throwable ignored) {
            }
        }
        return false;
    }

    public boolean setSpeed(float speed) {
        currentSpeed = Math.max(0.5f, Math.min(2.0f, speed));
        MediaPlayer mp = mediaPlayer;
        if (mp != null) {
            try {
                boolean wasPlaying = mp.isPlaying();
                applySpeed(mp, currentSpeed);
                if (!wasPlaying && mp.isPlaying()) {
                    mp.pause();
                }
                return true;
            } catch (Throwable ignored) {
            }
        }
        return true;
    }

    public boolean setVolume(float volume) {
        currentVolume = Math.max(0.0f, Math.min(1.0f, volume));
        MediaPlayer mp = mediaPlayer;
        if (mp != null) {
            try {
                mp.setVolume(currentVolume, currentVolume);
            } catch (Throwable ignored) {
            }
        }
        return true;
    }

    public boolean stop() {
        ++playToken;
        stopInternal(true);
        return true;
    }

    private void stopInternal(boolean emitStopped) {
        mainHandler.removeCallbacks(progressTicker);
        MediaPlayer mp = mediaPlayer;
        mediaPlayer = null;
        if (mp != null) {
            try {
                if (mp.isPlaying()) mp.stop();
            } catch (Throwable ignored) {
            }
            try {
                mp.reset();
                mp.release();
            } catch (Throwable ignored) {
            }
        }
        abandonAudioFocus();
        unregisterNoisyReceiver();
        if (emitStopped) {
            emitPlayback("stopped", 0, 0, null);
        }
    }

    public boolean downloadSurah(String reciterId, int surah, int totalAyahs) {
        final String safeReciter = sanitizeReciter(reciterId);
        if (isDownloadingSurah.get()) {
            return false;
        }
        cancelDownloadFlag.set(false);
        isDownloadingSurah.set(true);

        downloadExecutor.execute(() -> {
            int downloaded = 0;
            String err = null;
            try {
                for (int a = 1; a <= totalAyahs; a++) {
                    if (isAyahCached(safeReciter, surah, a)) {
                        downloaded++;
                    }
                }
                emitDownload(safeReciter, surah, downloaded, totalAyahs, downloaded >= totalAyahs, null);

                if (downloaded < totalAyahs) {
                    if (!isNetworkAvailable()) {
                        err = "NO_INTERNET";
                    } else {
                        for (int a = 1; a <= totalAyahs; a++) {
                            if (cancelDownloadFlag.get()) {
                                err = "CANCELLED";
                                break;
                            }
                            if (isAyahCached(safeReciter, surah, a)) {
                                continue;
                            }
                            boolean ok = downloadAyahFile(safeReciter, surah, a);
                            if (!ok) {
                                err = isNetworkAvailable() ? "DOWNLOAD_FAILED" : "NO_INTERNET";
                                break;
                            }
                            downloaded++;
                            emitDownload(safeReciter, surah, downloaded, totalAyahs, downloaded >= totalAyahs, null);
                        }
                    }
                }
            } finally {
                isDownloadingSurah.set(false);
                emitDownload(safeReciter, surah, downloaded, totalAyahs, err == null && downloaded >= totalAyahs, err);
            }
        });
        return true;
    }

    public boolean cancelSurahDownload() {
        cancelDownloadFlag.set(true);
        return true;
    }

    public Map<String, Object> getSurahAudioStatus(String reciterId, int surah, int totalAyahs) {
        String safeReciter = sanitizeReciter(reciterId);
        int count = 0;
        long bytes = 0L;
        for (int a = 1; a <= totalAyahs; a++) {
            File f = audioFileFor(safeReciter, surah, a);
            if (f.exists() && f.length() > 2048L) {
                count++;
                bytes += f.length();
            }
        }
        Map<String, Object> map = new HashMap<>();
        map.put("reciterId", safeReciter);
        map.put("surah", surah);
        map.put("downloadedCount", count);
        map.put("totalAyahs", totalAyahs);
        map.put("isComplete", count >= totalAyahs && totalAyahs > 0);
        map.put("sizeBytes", bytes);
        return map;
    }

    public boolean deleteSurahAudio(String reciterId, int surah, int totalAyahs) {
        String safeReciter = sanitizeReciter(reciterId);
        if (currentReciter.equals(safeReciter) && currentSurah == surah) {
            stop();
        }
        for (int a = 1; a <= totalAyahs; a++) {
            File f = audioFileFor(safeReciter, surah, a);
            if (f.exists()) {
                //noinspection ResultOfMethodCallIgnored
                f.delete();
            }
        }
        return true;
    }

    public long getTotalAudioCacheBytes() {
        File root = new File(appContext.getFilesDir(), "quran_audio");
        return folderSize(root);
    }

    private long folderSize(File dir) {
        if (dir == null || !dir.exists()) return 0L;
        long total = 0L;
        File[] files = dir.listFiles();
        if (files == null) return 0L;
        for (File f : files) {
            if (f.isDirectory()) total += folderSize(f);
            else total += f.length();
        }
        return total;
    }

    private void requestAudioFocus() {
        if (audioManager == null) return;
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                if (focusRequest == null) {
                    focusRequest = new AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                            .setAudioAttributes(new AudioAttributes.Builder()
                                    .setUsage(AudioAttributes.USAGE_MEDIA)
                                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                                    .build())
                            .setOnAudioFocusChangeListener(focusChangeListener)
                            .build();
                }
                audioManager.requestAudioFocus(focusRequest);
            } else {
                //noinspection deprecation
                audioManager.requestAudioFocus(focusChangeListener, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN);
            }
        } catch (Throwable ignored) {
        }
    }

    private void abandonAudioFocus() {
        if (audioManager == null) return;
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && focusRequest != null) {
                audioManager.abandonAudioFocusRequest(focusRequest);
            } else {
                //noinspection deprecation
                audioManager.abandonAudioFocus(focusChangeListener);
            }
        } catch (Throwable ignored) {
        }
    }

    private void registerNoisyReceiver() {
        if (noisyReceiverRegistered) return;
        try {
            appContext.registerReceiver(becomingNoisyReceiver, new IntentFilter(AudioManager.ACTION_AUDIO_BECOMING_NOISY));
            noisyReceiverRegistered = true;
        } catch (Throwable ignored) {
        }
    }

    private void unregisterNoisyReceiver() {
        if (!noisyReceiverRegistered) return;
        try {
            appContext.unregisterReceiver(becomingNoisyReceiver);
        } catch (Throwable ignored) {
        }
        noisyReceiverRegistered = false;
    }

    private void emitPlayback(String state, int posMs, int durMs, String errorCode) {
        AudioEventListener l = listener;
        if (l == null) return;
        Map<String, Object> ev = new HashMap<>();
        ev.put("type", "playback");
        ev.put("state", state);
        ev.put("positionMs", posMs);
        ev.put("durationMs", durMs);
        ev.put("surah", currentSurah);
        ev.put("ayah", currentAyah);
        ev.put("reciterId", currentReciter);
        ev.put("isOffline", currentIsOffline);
        if (errorCode != null) ev.put("errorCode", errorCode);
        mainHandler.post(() -> {
            AudioEventListener current = listener;
            if (current != null) current.onEvent(ev);
        });
    }

    private void emitDownload(String reciterId, int surah, int downloaded, int total, boolean done, String errorCode) {
        AudioEventListener l = listener;
        if (l == null) return;
        Map<String, Object> ev = new HashMap<>();
        ev.put("type", "download");
        ev.put("reciterId", reciterId);
        ev.put("surah", surah);
        ev.put("downloaded", downloaded);
        ev.put("total", total);
        ev.put("done", done);
        if (errorCode != null) ev.put("errorCode", errorCode);
        mainHandler.post(() -> {
            AudioEventListener current = listener;
            if (current != null) current.onEvent(ev);
        });
    }

    public void shutdown() {
        cancelDownloadFlag.set(true);
        stopInternal(false);
        ioExecutor.shutdownNow();
        downloadExecutor.shutdownNow();
    }
}
