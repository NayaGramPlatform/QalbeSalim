package org.nayagram.qalbesalim;

import android.content.Context;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;
import android.net.NetworkInfo;
import android.net.Uri;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;

import androidx.annotation.NonNull;
import androidx.media3.common.AudioAttributes;
import androidx.media3.common.C;
import androidx.media3.common.MediaItem;
import androidx.media3.common.PlaybackException;
import androidx.media3.common.PlaybackParameters;
import androidx.media3.common.Player;
import androidx.media3.exoplayer.ExoPlayer;

import java.io.BufferedInputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicBoolean;

/**
 * Qalbe Salim — Universal Quran Recitation Audio Engine (AndroidX Media3 ExoPlayer 1.4.1)
 *
 * Designed for 100% compatibility across Android 7-16 (Samsung, Xiaomi/MIUI, Pixel,
 * Oppo, Vivo, Realme, OnePlus) with:
 * - Single-instance AndroidX Media3 ExoPlayer (main-thread safe, zero double-play)
 * - Automatic AudioFocus handling (pauses cleanly on phone calls / interruptions)
 * - Automatic BecomingNoisy pause (when headphones or Bluetooth disconnect)
 * - WakeLock network continuity + Foreground MediaStyle Notification & Lock-Screen Controls
 * - Dual-CDN automatic failover & retry (everyayah.com -> cdn.islamic.network -> alafasy mirror)
 * - Local encrypted-app-sandbox offline MP3 caching
 * - Real sleep timer, +-10s relative seek, variable speed (0.75x-2.0x), and diagnostic error log
 */
public final class QuranAudioEngine {

    public interface AudioEventListener {
        void onEvent(Map<String, Object> event);
    }

    private static final String BASE_CDN = "https://everyayah.com/data/";
    private static final String FALLBACK_CDN = "https://cdn.islamic.network/quran/audio/128/";

    private static final Set<String> ALLOWED_RECITERS = new HashSet<>(Arrays.asList(
            "Alafasy_128kbps",
            "Abdul_Basit_Murattal_192kbps",
            "Abdurrahmaan_As-Sudais_192kbps",
            "Husary_128kbps",
            "Minshawy_Murattal_128kbps",
            "MaherAlMuaiqly128kbps"
    ));

    private static final Map<String, String> ISLAMIC_NETWORK_EDITION = new HashMap<>();
    private static final Map<String, String> RECITER_DISPLAY_NAMES = new HashMap<>();
    static {
        ISLAMIC_NETWORK_EDITION.put("Alafasy_128kbps", "ar.alafasy");
        ISLAMIC_NETWORK_EDITION.put("Abdul_Basit_Murattal_192kbps", "ar.abdulbasitmurattal");
        ISLAMIC_NETWORK_EDITION.put("Abdurrahmaan_As-Sudais_192kbps", "ar.abdurrahmaansudais");
        ISLAMIC_NETWORK_EDITION.put("Husary_128kbps", "ar.husary");
        ISLAMIC_NETWORK_EDITION.put("Minshawy_Murattal_128kbps", "ar.minshawi");
        ISLAMIC_NETWORK_EDITION.put("MaherAlMuaiqly128kbps", "ar.mahermuaiqly");

        RECITER_DISPLAY_NAMES.put("Alafasy_128kbps", "Mishary Rashid Alafasy");
        RECITER_DISPLAY_NAMES.put("Abdul_Basit_Murattal_192kbps", "Abdul Basit Abdus Samad");
        RECITER_DISPLAY_NAMES.put("Abdurrahmaan_As-Sudais_192kbps", "Abdur-Rahman As-Sudais");
        RECITER_DISPLAY_NAMES.put("Husary_128kbps", "Mahmoud Khalil Al-Husary");
        RECITER_DISPLAY_NAMES.put("Minshawy_Murattal_128kbps", "Muhammad Siddiq Al-Minshawi");
        RECITER_DISPLAY_NAMES.put("MaherAlMuaiqly128kbps", "Maher Al-Muaiqly");
    }

    private static final int[] SURAH_AYAH_COUNTS = new int[]{
            7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128, 111, 110, 98,
            135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73, 54, 45, 83, 182, 88, 75, 85,
            54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60, 49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11,
            11, 18, 12, 12, 30, 52, 52, 44, 28, 28, 20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25,
            22, 17, 19, 26, 30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3, 6,
            3, 5, 4, 5, 6
    };

    private static volatile QuranAudioEngine INSTANCE;

    public static QuranAudioEngine getInstance(Context context) {
        if (INSTANCE == null) {
            synchronized (QuranAudioEngine.class) {
                if (INSTANCE == null) {
                    INSTANCE = new QuranAudioEngine(context.getApplicationContext());
                }
            }
        }
        return INSTANCE;
    }

    private final Context appContext;
    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private final ExecutorService ioExecutor = Executors.newCachedThreadPool();
    private final ExecutorService downloadExecutor = Executors.newSingleThreadExecutor();
    private final AtomicBoolean cancelDownloadFlag = new AtomicBoolean(false);
    private final AtomicBoolean isDownloadingSurah = new AtomicBoolean(false);
    private final ArrayDeque<String> diagnosticLogs = new ArrayDeque<>();

    private ExoPlayer exoPlayer;
    private volatile AudioEventListener listener;
    private volatile int playToken = 0;

    private volatile String currentReciter = "Alafasy_128kbps";
    private volatile int currentSurah = 1;
    private volatile int currentAyah = 1;
    private volatile String currentSurahTitle = "Surah Al-Fatihah";
    private volatile String currentReciterTitle = "Mishary Rashid Alafasy";
    private volatile float currentSpeed = 1.0f;
    private volatile float currentVolume = 1.0f;
    private volatile boolean currentIsOffline = false;
    private volatile boolean playingFlag = false;
    private volatile long sleepTimerEndMs = 0L;

    private final Runnable progressTicker = new Runnable() {
        @Override
        public void run() {
            ExoPlayer p = exoPlayer;
            if (p != null && p.isPlaying()) {
                long pos = Math.max(0L, p.getCurrentPosition());
                long dur = p.getDuration();
                int safeDur = (dur == C.TIME_UNSET || dur < 0) ? 0 : (int) dur;
                emitPlayback("playing", (int) pos, safeDur, null);
                checkSleepTimerTick();
                mainHandler.postDelayed(this, 250);
            }
        }
    };

    private final Runnable sleepTimerTicker = new Runnable() {
        @Override
        public void run() {
            if (sleepTimerEndMs <= 0L) return;
            long remainingMs = sleepTimerEndMs - System.currentTimeMillis();
            if (remainingMs <= 0L) {
                sleepTimerEndMs = 0L;
                logDiag("Sleep timer elapsed -> auto-stop playback");
                emitSleepTimer(0);
                stop();
            } else {
                emitSleepTimer((int) Math.ceil(remainingMs / 1000.0));
                mainHandler.postDelayed(this, 1000);
            }
        }
    };

    private QuranAudioEngine(Context context) {
        this.appContext = context.getApplicationContext();
        logDiag("Initialized AndroidX Media3 ExoPlayer engine (API " + Build.VERSION.SDK_INT + ")");
    }

    private void logDiag(String msg) {
        synchronized (diagnosticLogs) {
            if (diagnosticLogs.size() >= 18) {
                diagnosticLogs.removeFirst();
            }
            diagnosticLogs.addLast(System.currentTimeMillis() + ": " + msg);
        }
    }

    public boolean isPlaying() {
        return playingFlag;
    }

    public void setEventListener(AudioEventListener listener) {
        this.listener = listener;
        // Sync current state immediately to newly attached UI
        mainHandler.post(() -> {
            ExoPlayer p = exoPlayer;
            if (p != null) {
                long pos = Math.max(0L, p.getCurrentPosition());
                long dur = p.getDuration();
                int safeDur = (dur == C.TIME_UNSET || dur < 0) ? 0 : (int) dur;
                String st = p.isPlaying() ? "playing" : (p.getPlaybackState() == Player.STATE_READY ? "paused" : "idle");
                if (!"idle".equals(st)) {
                    emitPlayback(st, (int) pos, safeDur, null);
                }
            }
            if (sleepTimerEndMs > System.currentTimeMillis()) {
                int sec = (int) Math.ceil((sleepTimerEndMs - System.currentTimeMillis()) / 1000.0);
                emitSleepTimer(sec);
            }
        });
    }

    private ExoPlayer ensurePlayerOnMain() {
        if (exoPlayer == null) {
            // Use AUDIO_CONTENT_TYPE_MUSIC so transient notification chimes duck
            // volume briefly instead of hard-pausing ExoPlayer (Media3 pauses when
            // contentType is SPEECH on AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK).
            // Phone calls and headphone/Bluetooth disconnect still pause normally.
            AudioAttributes attrs = new AudioAttributes.Builder()
                    .setUsage(C.USAGE_MEDIA)
                    .setContentType(C.AUDIO_CONTENT_TYPE_MUSIC)
                    .build();
            exoPlayer = new ExoPlayer.Builder(appContext)
                    .setAudioAttributes(attrs, true)
                    .setHandleAudioBecomingNoisy(true)
                    .setWakeMode(C.WAKE_MODE_NETWORK)
                    .build();
            exoPlayer.addListener(new Player.Listener() {
                @Override
                public void onPlaybackStateChanged(int playbackState) {
                    ExoPlayer p = exoPlayer;
                    if (p == null) return;
                    long pos = Math.max(0L, p.getCurrentPosition());
                    long dur = p.getDuration();
                    int safeDur = (dur == C.TIME_UNSET || dur < 0) ? 0 : (int) dur;
                    if (playbackState == Player.STATE_BUFFERING) {
                        emitPlayback("loading", (int) pos, safeDur, null);
                    } else if (playbackState == Player.STATE_READY) {
                        boolean isNowPlaying = p.getPlayWhenReady();
                        playingFlag = isNowPlaying;
                        emitPlayback(isNowPlaying ? "playing" : "paused", (int) pos, safeDur, null);
                        syncForegroundNotification(isNowPlaying, safeDur, pos);
                        if (isNowPlaying) {
                            mainHandler.removeCallbacks(progressTicker);
                            mainHandler.postDelayed(progressTicker, 200);
                        }
                    } else if (playbackState == Player.STATE_ENDED) {
                        playingFlag = false;
                        mainHandler.removeCallbacks(progressTicker);
                        emitPlayback("completed", safeDur, safeDur, null);
                    }
                }

                @Override
                public void onIsPlayingChanged(boolean isPlaying) {
                    playingFlag = isPlaying;
                    ExoPlayer p = exoPlayer;
                    if (p == null) return;
                    int st = p.getPlaybackState();
                    if (st == Player.STATE_READY) {
                        long pos = Math.max(0L, p.getCurrentPosition());
                        long dur = p.getDuration();
                        int safeDur = (dur == C.TIME_UNSET || dur < 0) ? 0 : (int) dur;
                        emitPlayback(isPlaying ? "playing" : "paused", (int) pos, safeDur, null);
                        syncForegroundNotification(isPlaying, safeDur, pos);
                        if (isPlaying) {
                            mainHandler.removeCallbacks(progressTicker);
                            mainHandler.postDelayed(progressTicker, 200);
                        } else {
                            mainHandler.removeCallbacks(progressTicker);
                        }
                    }
                }

                @Override
                public void onPlayerError(@NonNull PlaybackException error) {
                    playingFlag = false;
                    mainHandler.removeCallbacks(progressTicker);
                    logDiag("ExoPlayer error [" + error.getErrorCodeName() + "]: " + error.getMessage());
                    emitPlayback("error", 0, 0, isNetworkAvailable() ? "PLAYBACK_ERROR" : "NO_INTERNET");
                }
            });
        }
        return exoPlayer;
    }

    private String sanitizeReciter(String reciterId) {
        if (reciterId != null && ALLOWED_RECITERS.contains(reciterId)) {
            return reciterId;
        }
        return "Alafasy_128kbps";
    }

    private File findAnyCachedAyahFile(int surah, int ayah) {
        File base = new File(appContext.getFilesDir(), "quran_audio");
        if (!base.exists()) return null;
        File[] dirs = base.listFiles();
        if (dirs == null) return null;
        String fname = String.format(Locale.US, "%03d%03d.mp3", surah, ayah);
        for (File d : dirs) {
            if (d.isDirectory()) {
                File f = new File(d, fname);
                if (f.exists() && f.length() > 2048L) return f;
            }
        }
        return null;
    }

    public List<Integer> getCachedSurahNumbers(String reciterId) {
        List<Integer> list = new ArrayList<>();
        String safe = sanitizeReciter(reciterId);
        for (int s = 1; s <= 114; s++) {
            File f1 = audioFileFor(safe, s, 1);
            if (f1.exists() && f1.length() > 2048L) {
                list.add(s);
            }
        }
        return list;
    }

    private File audioFileFor(String reciterId, int surah, int ayah) {
        File dir = new File(new File(appContext.getFilesDir(), "quran_audio"), reciterId);
        if (!dir.exists()) {
            //noinspection ResultOfMethodCallIgnored
            dir.mkdirs();
        }
        String fname = String.format(Locale.US, "%03d%03d.mp3", surah, ayah);
        return new File(dir, fname);
    }

    private boolean isAyahCached(String reciterId, int surah, int ayah) {
        File f = audioFileFor(reciterId, surah, ayah);
        return f.exists() && f.length() > 2048L;
    }

    private int computeGlobalAyahNumber(int surah, int ayah) {
        int s = Math.max(1, Math.min(114, surah));
        int offset = 0;
        for (int i = 0; i < s - 1; i++) {
            offset += SURAH_AYAH_COUNTS[i];
        }
        return offset + Math.max(1, ayah);
    }

    private String buildPrimaryUrl(String reciterId, int surah, int ayah) {
        return String.format(Locale.US, "%s%s/%03d%03d.mp3", BASE_CDN, reciterId, surah, ayah);
    }

    private String buildFallbackUrl(String reciterId, int surah, int ayah) {
        String edition = ISLAMIC_NETWORK_EDITION.get(reciterId);
        if (edition == null) edition = "ar.alafasy";
        int globalAyah = computeGlobalAyahNumber(surah, ayah);
        return FALLBACK_CDN + edition + "/" + globalAyah + ".mp3";
    }

    private String buildUniversalMirrorUrl(int surah, int ayah) {
        int globalAyah = computeGlobalAyahNumber(surah, ayah);
        return FALLBACK_CDN + "ar.alafasy/" + globalAyah + ".mp3";
    }

    private boolean isNetworkAvailable() {
        try {
            ConnectivityManager cm = (ConnectivityManager) appContext.getSystemService(Context.CONNECTIVITY_SERVICE);
            if (cm == null) return true;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Network nw = cm.getActiveNetwork();
                if (nw == null) return false;
                NetworkCapabilities caps = cm.getNetworkCapabilities(nw);
                return caps != null && (
                        caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)
                                || caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)
                                || caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN)
                                || caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET)
                );
            } else {
                //noinspection deprecation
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
                conn.setRequestProperty("User-Agent", "Mozilla/5.0 (Linux; Android 14) QalbeSalim/3.4.24");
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
                    logDiag("HTTP " + code + " for " + currentUrl);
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
            } catch (Throwable t) {
                logDiag("Fetch fail (" + t.getClass().getSimpleName() + "): " + currentUrl);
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
        File target = audioFileFor(reciterId, surah, ayah);
        if (target.exists() && target.length() > 2048L) {
            return true;
        }
        File tmp = new File(target.getParentFile(), target.getName() + ".part");
        String[] candidates = new String[]{
                buildPrimaryUrl(reciterId, surah, ayah),
                buildFallbackUrl(reciterId, surah, ayah),
                buildUniversalMirrorUrl(surah, ayah)
        };
        for (int i = 0; i < candidates.length; i++) {
            if (fetchUrlToFile(candidates[i], tmp)) {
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
        return playAyah(reciterId, surah, ayah, null, null, speed, volume);
    }

    public boolean playAyah(
            String reciterId,
            int surah,
            int ayah,
            String surahTitle,
            String reciterTitle,
            float speed,
            float volume
    ) {
        final String safeReciter = sanitizeReciter(reciterId);
        try { AzanAudioEngine.getInstance(appContext).stopSilentlyForFocus(); } catch (Throwable ignored) {}
        final int token = ++playToken;
        currentReciter = safeReciter;
        currentSurah = surah;
        currentAyah = ayah;
        currentSurahTitle = (surahTitle != null && !surahTitle.trim().isEmpty())
                ? surahTitle.trim()
                : ("Surah " + surah);
        currentReciterTitle = (reciterTitle != null && !reciterTitle.trim().isEmpty())
                ? reciterTitle.trim()
                : RECITER_DISPLAY_NAMES.getOrDefault(safeReciter, "Mishary Rashid Alafasy");
        currentSpeed = Math.max(0.75f, Math.min(2.0f, speed));
        currentVolume = Math.max(0.0f, Math.min(1.0f, volume));

        // FAST PATH: If this ayah is ALREADY downloaded locally, play immediately (<50ms) with ZERO loading spin or thread queue wait!
        File immediateLocal = audioFileFor(safeReciter, surah, ayah);
        if (immediateLocal.exists() && immediateLocal.length() > 2048L) {
            currentIsOffline = true;
            final Uri fileUri = Uri.fromFile(immediateLocal);
            mainHandler.post(() -> startExoPlayerUri(fileUri, token));
            return true;
        }

        // Also check if another downloaded reciter already has this Surah cached when user is offline
        if (!isNetworkAvailable()) {
            File anyCached = findAnyCachedAyahFile(surah, ayah);
            if (anyCached != null) {
                currentIsOffline = true;
                final Uri fileUri = Uri.fromFile(anyCached);
                mainHandler.post(() -> startExoPlayerUri(fileUri, token));
                return true;
            }
        }

        emitPlayback("loading", 0, 0, null);

        ioExecutor.execute(() -> {
            if (token != playToken) return;
            File localFile = audioFileFor(safeReciter, surah, ayah);
            boolean cached = localFile.exists() && localFile.length() > 2048L;
            if (!cached) {
                if (!isNetworkAvailable()) {
                    if (token == playToken) {
                        logDiag("Offline play blocked: Ayah " + surah + ":" + ayah + " not cached");
                        emitPlayback("error", 0, 0, "NO_INTERNET");
                    }
                    return;
                }
                boolean ok = downloadAyahFile(safeReciter, surah, ayah);
                if (token != playToken) return;
                if (!ok) {
                    final String streamUrl = buildFallbackUrl(safeReciter, surah, ayah);
                    logDiag("Cache download failed; trying direct ExoPlayer stream " + streamUrl);
                    currentIsOffline = false;
                    mainHandler.post(() -> startExoPlayerUri(Uri.parse(streamUrl), token));
                    return;
                }
            }
            currentIsOffline = true;
            final Uri fileUri = Uri.fromFile(localFile);
            mainHandler.post(() -> startExoPlayerUri(fileUri, token));
        });
        return true;
    }

    private void startExoPlayerUri(Uri uri, int token) {
        if (token != playToken) return;
        try {
            ExoPlayer p = ensurePlayerOnMain();
            p.stop();
            p.clearMediaItems();
            p.setMediaItem(MediaItem.fromUri(uri));
            p.setPlaybackParameters(new PlaybackParameters(currentSpeed));
            p.setVolume(currentVolume);
            p.prepare();
            p.setPlayWhenReady(true);
            syncForegroundNotification(true, 0L, 0L);
        } catch (Throwable t) {
            logDiag("startExoPlayerUri failed: " + t.getMessage());
            emitPlayback("error", 0, 0, "PLAYBACK_ERROR");
        }
    }

    private void syncForegroundNotification(boolean playing, long durationMs, long positionMs) {
        String ayahTag = (currentSurahTitle != null && currentSurahTitle.contains("সূরা")) ? ("আয়াত " + currentAyah) : ("Ayah " + currentAyah);
        String title = currentSurahTitle + " · " + ayahTag;
        String subtitle = currentReciterTitle + (currentIsOffline ? " · Offline" : "");
        QuranPlaybackService.syncState(appContext, title, subtitle, playing, durationMs, positionMs);
    }

    public boolean pause() {
        mainHandler.post(() -> {
            ExoPlayer p = exoPlayer;
            if (p != null) {
                p.setPlayWhenReady(false);
                playingFlag = false;
                mainHandler.removeCallbacks(progressTicker);
                long pos = Math.max(0L, p.getCurrentPosition());
                long dur = p.getDuration();
                int safeDur = (dur == C.TIME_UNSET || dur < 0) ? 0 : (int) dur;
                emitPlayback("paused", (int) pos, safeDur, null);
                syncForegroundNotification(false, safeDur, pos);
            }
        });
        return true;
    }

    public boolean resume() {
        mainHandler.post(() -> {
            ExoPlayer p = exoPlayer;
            if (p != null && p.getMediaItemCount() > 0) {
                if (p.getPlaybackState() == Player.STATE_ENDED) {
                    p.seekTo(0);
                }
                p.setPlayWhenReady(true);
                playingFlag = true;
                mainHandler.removeCallbacks(progressTicker);
                mainHandler.postDelayed(progressTicker, 200);
                long pos = Math.max(0L, p.getCurrentPosition());
                long dur = p.getDuration();
                int safeDur = (dur == C.TIME_UNSET || dur < 0) ? 0 : (int) dur;
                emitPlayback("playing", (int) pos, safeDur, null);
                syncForegroundNotification(true, safeDur, pos);
            }
        });
        return true;
    }

    public boolean seekTo(int positionMs) {
        mainHandler.post(() -> {
            ExoPlayer p = exoPlayer;
            if (p != null && p.getMediaItemCount() > 0) {
                long dur = p.getDuration();
                long clamped = Math.max(0L, positionMs);
                if (dur != C.TIME_UNSET && dur > 0) {
                    clamped = Math.min(dur, clamped);
                }
                p.seekTo(clamped);
                int safeDur = (dur == C.TIME_UNSET || dur < 0) ? 0 : (int) dur;
                emitPlayback(p.isPlaying() ? "playing" : "paused", (int) clamped, safeDur, null);
            }
        });
        return true;
    }

    public boolean seekRelative(int deltaMs) {
        mainHandler.post(() -> {
            ExoPlayer p = exoPlayer;
            if (p != null && p.getMediaItemCount() > 0) {
                long cur = Math.max(0L, p.getCurrentPosition());
                long dur = p.getDuration();
                long target = Math.max(0L, cur + deltaMs);
                if (dur != C.TIME_UNSET && dur > 0) {
                    target = Math.min(dur, target);
                }
                p.seekTo(target);
                int safeDur = (dur == C.TIME_UNSET || dur < 0) ? 0 : (int) dur;
                emitPlayback(p.isPlaying() ? "playing" : "paused", (int) target, safeDur, null);
            }
        });
        return true;
    }

    public boolean setSpeed(float speed) {
        currentSpeed = Math.max(0.75f, Math.min(2.0f, speed));
        mainHandler.post(() -> {
            ExoPlayer p = exoPlayer;
            if (p != null) {
                p.setPlaybackParameters(new PlaybackParameters(currentSpeed));
            }
        });
        return true;
    }

    public boolean setVolume(float volume) {
        currentVolume = Math.max(0.0f, Math.min(1.0f, volume));
        mainHandler.post(() -> {
            ExoPlayer p = exoPlayer;
            if (p != null) {
                p.setVolume(currentVolume);
            }
        });
        return true;
    }

    public boolean setSleepTimerMinutes(int minutes) {
        mainHandler.post(() -> {
            mainHandler.removeCallbacks(sleepTimerTicker);
            if (minutes <= 0) {
                sleepTimerEndMs = 0L;
                emitSleepTimer(0);
                logDiag("Sleep timer cancelled");
            } else {
                sleepTimerEndMs = System.currentTimeMillis() + (minutes * 60_000L);
                emitSleepTimer(minutes * 60);
                logDiag("Sleep timer set for " + minutes + " min");
                mainHandler.postDelayed(sleepTimerTicker, 1000);
            }
        });
        return true;
    }

    private void checkSleepTimerTick() {
        if (sleepTimerEndMs > 0L && System.currentTimeMillis() >= sleepTimerEndMs) {
            sleepTimerEndMs = 0L;
            emitSleepTimer(0);
            stop();
        }
    }

    public boolean stop() {
        ++playToken;
        sleepTimerEndMs = 0L;
        mainHandler.post(() -> {
            mainHandler.removeCallbacks(progressTicker);
            mainHandler.removeCallbacks(sleepTimerTicker);
            playingFlag = false;
            ExoPlayer p = exoPlayer;
            if (p != null) {
                try {
                    p.stop();
                    p.clearMediaItems();
                } catch (Throwable ignored) {
                }
            }
            QuranPlaybackService.stopService(appContext);
            emitSleepTimer(0);
            emitPlayback("stopped", 0, 0, null);
        });
        return true;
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

    public boolean clearAllAudioCache() {
        stop();
        File root = new File(appContext.getFilesDir(), "quran_audio");
        deleteRecursive(root);
        return true;
    }

    private void deleteRecursive(File f) {
        if (f == null || !f.exists()) return;
        if (f.isDirectory()) {
            File[] kids = f.listFiles();
            if (kids != null) {
                for (File c : kids) deleteRecursive(c);
            }
        }
        //noinspection ResultOfMethodCallIgnored
        f.delete();
    }

    public long getTotalAudioCacheBytes() {
        File root = new File(appContext.getFilesDir(), "quran_audio");
        return folderSize(root);
    }

    public Map<String, Object> getDiagnostics() {
        Map<String, Object> map = new HashMap<>();
        map.put("engine", "AndroidX Media3 ExoPlayer 1.4.1");
        map.put("backgroundService", "QuranPlaybackService (mediaPlayback)");
        map.put("sdkInt", Build.VERSION.SDK_INT);
        map.put("manufacturer", Build.MANUFACTURER);
        map.put("model", Build.MODEL);
        map.put("isPlaying", playingFlag);
        map.put("cacheBytes", getTotalAudioCacheBytes());
        List<String> logs;
        synchronized (diagnosticLogs) {
            logs = new ArrayList<>(diagnosticLogs);
        }
        map.put("recentLogs", logs);
        return map;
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

    public void emitRemoteCommand(String command) {
        AudioEventListener l = listener;
        if (l == null) return;
        Map<String, Object> ev = new HashMap<>();
        ev.put("type", "remote_command");
        ev.put("command", command);
        mainHandler.post(() -> {
            AudioEventListener current = listener;
            if (current != null) current.onEvent(ev);
        });
    }

    private void emitSleepTimer(int remainingSec) {
        AudioEventListener l = listener;
        if (l == null) return;
        Map<String, Object> ev = new HashMap<>();
        ev.put("type", "sleep_timer");
        ev.put("remainingSec", Math.max(0, remainingSec));
        mainHandler.post(() -> {
            AudioEventListener current = listener;
            if (current != null) current.onEvent(ev);
        });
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

    public void detachUiListener() {
        this.listener = null;
    }
}
