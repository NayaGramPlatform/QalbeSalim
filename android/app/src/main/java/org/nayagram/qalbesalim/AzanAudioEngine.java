package org.nayagram.qalbesalim;

import android.content.Context;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;
import android.net.Uri;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import androidx.annotation.NonNull;
import androidx.media3.common.AudioAttributes;
import androidx.media3.common.C;
import androidx.media3.common.MediaItem;
import androidx.media3.common.PlaybackException;
import androidx.media3.common.Player;
import androidx.media3.datasource.DefaultDataSource;
import androidx.media3.datasource.DefaultHttpDataSource;
import androidx.media3.exoplayer.ExoPlayer;
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Qalbe Salim — Zero-Download Built-In Offline Adhan Audio Engine (Media3 ExoPlayer 1.4.1)
 * All 10 authentic Muezzin voices are embedded directly inside res/raw/ so:
 * - Zero internet & zero download required (works permanently offline out of the box)
 * - Never asks to re-download even after cache cleanup or device reboot
 * - Still supports custom user-imported MP3/M4A Adhan files in private filesDir
 */
public final class AzanAudioEngine {

    private static final String USER_AGENT =
            "Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 Chrome/126.0.0.0 Mobile Safari/537.36 QalbeSalim/3.4.24";
    private static final String GLOBAL_SAFE_MIRROR = "https://cdn.aladhan.com/audio/adhans/a1.mp3";
    public static final String RAW_PREFIX = "raw://";

    private static final Map<String, Integer> BUNDLED_RAW_MAP;
    static {
        Map<String, Integer> m = new LinkedHashMap<>();
        m.put("makkah_haram", R.raw.adhan_makkah_haram);
        m.put("madinah_nabawi", R.raw.adhan_madinah_nabawi);
        m.put("alafasy_kuwait", R.raw.adhan_alafasy_kuwait);
        m.put("aqsa_jerusalem", R.raw.adhan_aqsa_jerusalem);
        m.put("egypt_cairo", R.raw.adhan_egypt_cairo);
        m.put("makkah_fajr", R.raw.adhan_makkah_fajr);
        m.put("istanbul_ottoman", R.raw.adhan_istanbul_ottoman);
        m.put("bosnia_sarajevo", R.raw.adhan_bosnia_sarajevo);
        m.put("aladhan_hd_makkah", R.raw.adhan_aladhan_hd_makkah);
        m.put("aladhan_hd_madinah", R.raw.adhan_aladhan_hd_madinah);
        BUNDLED_RAW_MAP = Collections.unmodifiableMap(m);
    }

    public static int getBundledRawResId(String idOrRawPath) {
        if (idOrRawPath == null || idOrRawPath.trim().isEmpty()) {
            return R.raw.adhan_makkah_haram;
        }
        String key = idOrRawPath.trim();
        if (key.startsWith(RAW_PREFIX)) {
            key = key.substring(RAW_PREFIX.length());
        }
        Integer res = BUNDLED_RAW_MAP.get(key);
        return res != null ? res : 0;
    }

    public static Uri rawUriFor(Context ctx, int rawResId) {
        return Uri.parse("android.resource://" + ctx.getPackageName() + "/" + rawResId);
    }

    public interface AzanEventListener {
        void onEvent(Map<String, Object> event);
    }

    private static volatile AzanAudioEngine instance;

    public static AzanAudioEngine getInstance(Context ctx) {
        if (instance == null) {
            synchronized (AzanAudioEngine.class) {
                if (instance == null) {
                    instance = new AzanAudioEngine(ctx);
                }
            }
        }
        return instance;
    }

    private final Context appContext;
    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private final ExecutorService downloadExec = Executors.newFixedThreadPool(2);
    private final List<String> diagLogs = new ArrayList<>();
    private ExoPlayer player;
    private volatile AzanEventListener listener;
    private volatile String currentId = "";
    private volatile String currentTitle = "Adhan";
    private volatile String currentFallbackUrl = "";
    private volatile boolean triedFallbackOnStream = false;
    private volatile boolean isPlaying = false;
    private volatile boolean isOffline = true;
    private volatile float currentVolume = 1.0f;
    private volatile boolean looping = false;

    private final Runnable progressTick = new Runnable() {
        @Override
        public void run() {
            ExoPlayer p = player;
            if (p != null && isPlaying) {
                int pos = (int) Math.max(0, p.getCurrentPosition());
                long rawDur = p.getDuration();
                int dur = (rawDur == C.TIME_UNSET || rawDur < 0) ? 0 : (int) rawDur;
                emitPlayback("playing", pos, dur, null);
                mainHandler.postDelayed(this, 350);
            }
        }
    };

    public AzanAudioEngine(Context context) {
        this.appContext = context.getApplicationContext();
    }

    public boolean isActive() {
        return currentId != null && !currentId.isEmpty() && player != null
                && (player.getPlaybackState() == Player.STATE_READY || player.getPlaybackState() == Player.STATE_BUFFERING);
    }

    public boolean isPlayingNow() {
        return isPlaying;
    }

    private void logDiag(String msg) {
        synchronized (diagLogs) {
            diagLogs.add(msg);
            if (diagLogs.size() > 30) diagLogs.remove(0);
        }
    }

    public void setEventListener(AzanEventListener l) {
        this.listener = l;
        if (l != null && currentId != null && !currentId.isEmpty()) {
            mainHandler.post(() -> {
                ExoPlayer p = player;
                int pos = p != null ? (int) Math.max(0, p.getCurrentPosition()) : 0;
                long rawDur = p != null ? p.getDuration() : C.TIME_UNSET;
                int dur = (rawDur == C.TIME_UNSET || rawDur < 0) ? 0 : (int) rawDur;
                String st = isPlaying ? "playing" : (p != null && p.getPlaybackState() == Player.STATE_BUFFERING ? "loading" : (p != null && p.getMediaItemCount() > 0 ? "paused" : "idle"));
                emitPlayback(st, pos, dur, null);
            });
        }
    }

    public void detachUiListener() {
        this.listener = null;
    }

    private File azanDir() {
        File dir = new File(appContext.getFilesDir(), "azan_audio");
        if (!dir.exists()) {
            //noinspection ResultOfMethodCallIgnored
            dir.mkdirs();
        }
        return dir;
    }

    private String safeId(String id) {
        if (id == null || id.trim().isEmpty()) return "makkah_haram";
        return id.replaceAll("[^a-zA-Z0-9_-]", "");
    }

    public File fileForId(String id) {
        return new File(azanDir(), safeId(id) + ".mp3");
    }

    public String getLocalPathIfDownloaded(String id) {
        String sid = safeId(id);
        File f = fileForId(sid);
        if (f.exists() && f.length() > 4096L) {
            return f.getAbsolutePath();
        }
        if (BUNDLED_RAW_MAP.containsKey(sid)) {
            return RAW_PREFIX + sid;
        }
        return "";
    }

    private void ensurePlayerOnMain() {
        if (player != null) return;
        DefaultHttpDataSource.Factory httpFactory = new DefaultHttpDataSource.Factory()
                .setUserAgent(USER_AGENT)
                .setAllowCrossProtocolRedirects(true)
                .setConnectTimeoutMs(15000)
                .setReadTimeoutMs(25000);
        DefaultDataSource.Factory dsFactory = new DefaultDataSource.Factory(appContext, httpFactory);

        player = new ExoPlayer.Builder(appContext)
                .setMediaSourceFactory(new DefaultMediaSourceFactory(dsFactory))
                .setHandleAudioBecomingNoisy(true)
                .setWakeMode(C.WAKE_MODE_LOCAL)
                .build();
        AudioAttributes attrs = new AudioAttributes.Builder()
                .setUsage(C.USAGE_MEDIA)
                .setContentType(C.AUDIO_CONTENT_TYPE_MUSIC)
                .build();
        player.setAudioAttributes(attrs, true);
        player.setVolume(currentVolume);
        player.setRepeatMode(looping ? Player.REPEAT_MODE_ONE : Player.REPEAT_MODE_OFF);
        player.addListener(new Player.Listener() {
            @Override
            public void onPlaybackStateChanged(int state) {
                ExoPlayer p = player;
                if (p == null) return;
                long rawDur = p.getDuration();
                int dur = (rawDur == C.TIME_UNSET || rawDur < 0) ? 0 : (int) rawDur;
                int pos = (int) Math.max(0, p.getCurrentPosition());
                if (state == Player.STATE_READY) {
                    isPlaying = p.getPlayWhenReady();
                    emitPlayback(isPlaying ? "playing" : "paused", pos, dur, null);
                    syncMediaNotification(isPlaying, dur, pos);
                    if (isPlaying) {
                        mainHandler.removeCallbacks(progressTick);
                        mainHandler.postDelayed(progressTick, 350);
                    }
                } else if (state == Player.STATE_ENDED) {
                    isPlaying = false;
                    mainHandler.removeCallbacks(progressTick);
                    emitPlayback("completed", dur, dur, null);
                    QuranPlaybackService.stopService(appContext);
                } else if (state == Player.STATE_BUFFERING) {
                    emitPlayback("loading", pos, dur, null);
                }
            }

            @Override
            public void onPlayWhenReadyChanged(boolean playWhenReady, int reason) {
                ExoPlayer p = player;
                if (p == null) return;
                if (p.getPlaybackState() == Player.STATE_READY) {
                    isPlaying = playWhenReady;
                    long rawDur = p.getDuration();
                    int dur = (rawDur == C.TIME_UNSET || rawDur < 0) ? 0 : (int) rawDur;
                    int pos = (int) Math.max(0, p.getCurrentPosition());
                    emitPlayback(isPlaying ? "playing" : "paused", pos, dur, null);
                    syncMediaNotification(isPlaying, dur, pos);
                    if (isPlaying) {
                        mainHandler.removeCallbacks(progressTick);
                        mainHandler.postDelayed(progressTick, 350);
                    } else {
                        mainHandler.removeCallbacks(progressTick);
                    }
                }
            }

            @Override
            public void onPlayerError(@NonNull PlaybackException error) {
                logDiag("Adhan playback error: " + error.getErrorCodeName());
                if (!triedFallbackOnStream) {
                    triedFallbackOnStream = true;
                    try {
                        Uri rawFallback = rawUriFor(appContext, R.raw.adhan_makkah_haram);
                        isOffline = true;
                        player.stop();
                        player.clearMediaItems();
                        player.setMediaItem(MediaItem.fromUri(rawFallback));
                        player.prepare();
                        player.setPlayWhenReady(true);
                        return;
                    } catch (Throwable ignored) {
                    }
                }
                isPlaying = false;
                mainHandler.removeCallbacks(progressTick);
                emitPlayback("error", 0, 0, "PLAYBACK_FAILED");
                QuranPlaybackService.stopService(appContext);
            }
        });
    }

    private void syncMediaNotification(boolean playing, long durMs, long posMs) {
        try {
            QuranPlaybackService.syncState(
                    appContext,
                    currentTitle,
                    "Qalbe Salim · Offline Adhan",
                    playing,
                    durMs,
                    posMs
            );
        } catch (Throwable ignored) {
        }
    }

    public boolean previewAzan(String id, String remoteUrl, String displayTitle) {
        return previewAzan(id, remoteUrl, GLOBAL_SAFE_MIRROR, displayTitle);
    }

    public boolean previewAzan(String id, String remoteUrl, String fallbackUrl, String displayTitle) {
        final String sid = safeId(id);
        final File local = fileForId(sid);
        final boolean hasLocalFile = local.exists() && local.length() > 4096L;
        final int bundledRes = getBundledRawResId(sid);
        final String cleanTitle = (displayTitle != null && !displayTitle.trim().isEmpty())
                ? displayTitle.trim() : "Adhan";

        // Stop any active Quran audio or alarm Adhan for clean Audio Focus
        try { QuranAudioEngine.getInstance(appContext).pause(); } catch (Throwable ignored) {}
        try { QalbeReminderReceiver.stopActiveAzan(); } catch (Throwable ignored) {}

        mainHandler.post(() -> {
            try {
                ensurePlayerOnMain();
                currentId = sid;
                currentTitle = cleanTitle;
                currentFallbackUrl = (fallbackUrl != null && !fallbackUrl.trim().isEmpty())
                        ? fallbackUrl.trim() : GLOBAL_SAFE_MIRROR;
                triedFallbackOnStream = false;

                Uri uri;
                if (hasLocalFile) {
                    isOffline = true;
                    uri = Uri.fromFile(local);
                    logDiag("Playing custom offline Adhan: " + sid);
                } else if (bundledRes != 0) {
                    isOffline = true;
                    uri = rawUriFor(appContext, bundledRes);
                    logDiag("Playing built-in offline Adhan: " + sid);
                } else if (remoteUrl != null && !remoteUrl.trim().isEmpty() && isNetworkAvailable()) {
                    isOffline = false;
                    uri = Uri.parse(remoteUrl.trim());
                    logDiag("Streaming Adhan: " + sid);
                } else {
                    isOffline = true;
                    uri = rawUriFor(appContext, R.raw.adhan_makkah_haram);
                }

                player.stop();
                player.clearMediaItems();
                player.setMediaItem(MediaItem.fromUri(uri));
                player.setVolume(currentVolume);
                player.setRepeatMode(looping ? Player.REPEAT_MODE_ONE : Player.REPEAT_MODE_OFF);
                emitPlayback("loading", 0, 0, null);
                player.prepare();
                player.setPlayWhenReady(true);
            } catch (Throwable t) {
                logDiag("previewAzan exception: " + t.getMessage());
                emitPlayback("error", 0, 0, "PLAYBACK_FAILED");
            }
        });
        return true;
    }

    public boolean pause() {
        mainHandler.post(() -> {
            if (player != null) {
                player.setPlayWhenReady(false);
                isPlaying = false;
                mainHandler.removeCallbacks(progressTick);
                int pos = (int) Math.max(0, player.getCurrentPosition());
                long rawDur = player.getDuration();
                int dur = (rawDur == C.TIME_UNSET || rawDur < 0) ? 0 : (int) rawDur;
                emitPlayback("paused", pos, dur, null);
                syncMediaNotification(false, dur, pos);
            }
        });
        return true;
    }

    public boolean resume() {
        mainHandler.post(() -> {
            if (player != null && player.getMediaItemCount() > 0) {
                try { QuranAudioEngine.getInstance(appContext).pause(); } catch (Throwable ignored) {}
                if (player.getPlaybackState() == Player.STATE_ENDED) {
                    player.seekTo(0);
                }
                player.setPlayWhenReady(true);
                isPlaying = true;
                long rDur = player.getDuration();
                int dMs = (rDur == C.TIME_UNSET || rDur < 0) ? 0 : (int) rDur;
                emitPlayback("playing", (int) Math.max(0, player.getCurrentPosition()), dMs, null);
                mainHandler.removeCallbacks(progressTick);
                mainHandler.postDelayed(progressTick, 300);
            }
        });
        return true;
    }

    public boolean stop() {
        mainHandler.post(() -> {
            isPlaying = false;
            mainHandler.removeCallbacks(progressTick);
            if (player != null) {
                try {
                    player.stop();
                    player.clearMediaItems();
                } catch (Throwable ignored) {
                }
            }
            emitPlayback("stopped", 0, 0, null);
            QuranPlaybackService.stopService(appContext);
        });
        return true;
    }

    public void stopSilentlyForFocus() {
        mainHandler.post(() -> {
            if (isPlaying && player != null) {
                isPlaying = false;
                mainHandler.removeCallbacks(progressTick);
                try { player.setPlayWhenReady(false); } catch (Throwable ignored) {}
                emitPlayback("paused", (int) Math.max(0, player.getCurrentPosition()), 0, null);
            }
        });
    }

    public boolean seekTo(int positionMs) {
        mainHandler.post(() -> {
            if (player != null) {
                player.seekTo(Math.max(0, positionMs));
            }
        });
        return true;
    }

    public boolean setVolume(float vol) {
        currentVolume = Math.max(0.0f, Math.min(1.0f, vol));
        mainHandler.post(() -> {
            if (player != null) {
                player.setVolume(currentVolume);
            }
        });
        return true;
    }

    public boolean setLooping(boolean loop) {
        looping = loop;
        mainHandler.post(() -> {
            if (player != null) {
                player.setRepeatMode(loop ? Player.REPEAT_MODE_ONE : Player.REPEAT_MODE_OFF);
            }
        });
        return true;
    }

    public boolean downloadAzan(String id, String remoteUrl) {
        return downloadAzan(id, remoteUrl, GLOBAL_SAFE_MIRROR);
    }

    public boolean downloadAzan(String id, String remoteUrl, String fallbackUrl) {
        final String sid = safeId(id);
        final File target = fileForId(sid);
        // All 10 bundled Adhans are ALREADY permanently offline — instant 100% completion!
        if (BUNDLED_RAW_MAP.containsKey(sid)) {
            emitDownload(sid, 100, true, null, RAW_PREFIX + sid);
            return true;
        }
        if (target.exists() && target.length() > 4096L) {
            emitDownload(sid, 100, true, null, target.getAbsolutePath());
            return true;
        }
        if (remoteUrl == null || remoteUrl.trim().isEmpty()) {
            emitDownload(sid, 0, false, "INVALID_URL", "");
            return false;
        }
        downloadExec.execute(() -> {
            if (!isNetworkAvailable()) {
                emitDownload(sid, 0, false, "NO_INTERNET", "");
                return;
            }
            List<String> urls = new ArrayList<>();
            urls.add(remoteUrl.trim());
            if (fallbackUrl != null && !fallbackUrl.trim().isEmpty() && !fallbackUrl.trim().equals(remoteUrl.trim())) {
                urls.add(fallbackUrl.trim());
            }
            if (!urls.contains(GLOBAL_SAFE_MIRROR)) {
                urls.add(GLOBAL_SAFE_MIRROR);
            }

            File tmp = new File(azanDir(), sid + ".tmp");
            for (String candidateUrl : urls) {
                if (downloadUrlToFile(sid, candidateUrl, tmp, target)) {
                    emitDownload(sid, 100, true, null, target.getAbsolutePath());
                    return;
                }
            }
            emitDownload(sid, 0, false, "DOWNLOAD_FAILED", "");
        });
        return true;
    }

    private boolean downloadUrlToFile(String sid, String initialUrl, File tmp, File target) {
        HttpURLConnection conn = null;
        try {
            String currentUrl = initialUrl;
            int status = -1;
            for (int hop = 0; hop < 5; hop++) {
                URL url = new URL(currentUrl);
                conn = (HttpURLConnection) url.openConnection();
                conn.setInstanceFollowRedirects(false);
                conn.setConnectTimeout(15000);
                conn.setReadTimeout(30000);
                conn.setRequestProperty("User-Agent", USER_AGENT);
                conn.setRequestProperty("Accept", "audio/mpeg, audio/*;q=0.9, */*;q=0.5");
                conn.connect();
                status = conn.getResponseCode();
                if (status == HttpURLConnection.HTTP_MOVED_PERM
                        || status == HttpURLConnection.HTTP_MOVED_TEMP
                        || status == HttpURLConnection.HTTP_SEE_OTHER
                        || status == 307 || status == 308) {
                    String next = conn.getHeaderField("Location");
                    conn.disconnect();
                    conn = null;
                    if (next == null || next.isEmpty()) return false;
                    currentUrl = new URL(url, next).toString();
                    continue;
                }
                break;
            }
            if (status < 200 || status >= 300 || conn == null) return false;
            int total = conn.getContentLength();
            long downloaded = 0;
            int lastPct = -1;
            try (InputStream in = conn.getInputStream();
                 FileOutputStream out = new FileOutputStream(tmp)) {
                byte[] buf = new byte[16384];
                int n;
                while ((n = in.read(buf)) != -1) {
                    out.write(buf, 0, n);
                    downloaded += n;
                    int pct = total > 0 ? (int) Math.min(99, (downloaded * 100L) / total) : 50;
                    if (pct != lastPct) {
                        lastPct = pct;
                        emitDownload(sid, pct, false, null, "");
                    }
                }
                out.flush();
            }
            if (downloaded < 4096L) {
                //noinspection ResultOfMethodCallIgnored
                tmp.delete();
                return false;
            }
            if (target.exists()) {
                //noinspection ResultOfMethodCallIgnored
                target.delete();
            }
            if (!tmp.renameTo(target)) return false;
            return true;
        } catch (Throwable t) {
            try { if (tmp.exists()) tmp.delete(); } catch (Throwable ignored) {}
            return false;
        } finally {
            if (conn != null) {
                try { conn.disconnect(); } catch (Throwable ignored) {}
            }
        }
    }

    public boolean deleteAzan(String id) {
        String sid = safeId(id);
        // Bundled res/raw voices remain permanently available; only delete custom user files
        File f = fileForId(sid);
        if (f.exists()) {
            return f.delete();
        }
        return false;
    }

    public Map<String, Object> getAllDownloadedPaths() {
        Map<String, Object> out = new LinkedHashMap<>();
        // Always expose all 10 built-in offline Adhan voices first (never needs re-download!)
        for (String id : BUNDLED_RAW_MAP.keySet()) {
            out.put(id, RAW_PREFIX + id);
        }
        // Plus any custom imported files in filesDir
        File[] files = azanDir().listFiles();
        if (files != null) {
            for (File f : files) {
                if (f.isFile() && f.getName().endsWith(".mp3") && f.length() > 4096L) {
                    String id = f.getName().substring(0, f.getName().length() - 4);
                    out.put(id, f.getAbsolutePath());
                }
            }
        }
        return out;
    }

    public boolean clearAllAzans() {
        boolean deletedAny = false;
        File[] files = azanDir().listFiles();
        if (files != null) {
            for (File f : files) {
                if (f.isFile() && f.delete()) {
                    deletedAny = true;
                }
            }
        }
        return deletedAny;
    }

    public Map<String, Object> getStorageInfo() {
        Map<String, Object> out = new HashMap<>();
        long bytes = 0L;
        int customCount = 0;
        File[] files = azanDir().listFiles();
        if (files != null) {
            for (File f : files) {
                if (f.isFile() && f.getName().endsWith(".mp3") && f.length() > 4096L) {
                    bytes += f.length();
                    customCount++;
                }
            }
        }
        out.put("totalBytes", bytes);
        out.put("fileCount", BUNDLED_RAW_MAP.size() + customCount);
        out.put("downloaded", getAllDownloadedPaths());
        return out;
    }

    public boolean importCustomAudioUri(Uri uri) {
        Map<String, Object> res = importCustomAudioUri("custom_user", uri);
        Object ok = res.get("ok");
        return ok instanceof Boolean && (Boolean) ok;
    }

    public Map<String, Object> importCustomAudioUri(String id, Uri uri) {
        Map<String, Object> res = new HashMap<>();
        try {
            if (uri == null) {
                res.put("ok", false);
                res.put("error", "INVALID_URI");
                return res;
            }
            String sid = safeId(id);
            File target = fileForId(sid);
            long copied = 0L;
            try (InputStream in = appContext.getContentResolver().openInputStream(uri);
                 FileOutputStream out = new FileOutputStream(target)) {
                if (in == null) {
                    res.put("ok", false);
                    res.put("error", "OPEN_FAILED");
                    return res;
                }
                byte[] buf = new byte[16384];
                int n;
                while ((n = in.read(buf)) != -1) {
                    out.write(buf, 0, n);
                    copied += n;
                    if (copied > 25 * 1024 * 1024L) {
                        throw new IllegalStateException("Audio file exceeds 25 MB limit");
                    }
                }
                out.flush();
            }
            if (copied < 2048L) {
                //noinspection ResultOfMethodCallIgnored
                target.delete();
                res.put("ok", false);
                res.put("error", "EMPTY_FILE");
                return res;
            }
            res.put("ok", true);
            res.put("id", sid);
            res.put("path", target.getAbsolutePath());
            res.put("bytes", copied);
            return res;
        } catch (Throwable t) {
            res.put("ok", false);
            res.put("error", t.getMessage() != null ? t.getMessage() : "IMPORT_FAILED");
            return res;
        }
    }

    public Map<String, Object> getDiagnostics() {
        Map<String, Object> m = new HashMap<>();
        m.put("currentId", currentId);
        m.put("isPlaying", isPlaying);
        m.put("isOffline", isOffline);
        m.put("volume", currentVolume);
        m.put("looping", looping);
        m.put("downloadedCount", getAllDownloadedPaths().size());
        m.put("bundledCount", BUNDLED_RAW_MAP.size());
        synchronized (diagLogs) {
            m.put("logs", new ArrayList<>(diagLogs));
        }
        return m;
    }

    private boolean isNetworkAvailable() {
        try {
            ConnectivityManager cm = (ConnectivityManager) appContext.getSystemService(Context.CONNECTIVITY_SERVICE);
            if (cm == null) return false;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Network nw = cm.getActiveNetwork();
                if (nw == null) return false;
                NetworkCapabilities caps = cm.getNetworkCapabilities(nw);
                return caps != null && (caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)
                        || caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)
                        || caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET));
            }
            return true;
        } catch (Throwable ignored) {
            return true;
        }
    }

    private void emitPlayback(String state, int posMs, int durMs, String errorCode) {
        AzanEventListener l = listener;
        if (l == null) return;
        Map<String, Object> map = new HashMap<>();
        map.put("type", "azan_playback");
        map.put("id", currentId);
        map.put("state", state);
        map.put("positionMs", posMs);
        map.put("durationMs", durMs);
        map.put("isOffline", isOffline);
        map.put("volume", (double) currentVolume);
        map.put("looping", looping);
        if (errorCode != null) map.put("errorCode", errorCode);
        mainHandler.post(() -> {
            AzanEventListener active = listener;
            if (active != null) active.onEvent(map);
        });
    }

    private void emitDownload(String id, int pct, boolean done, String err, String path) {
        AzanEventListener l = listener;
        if (l == null) return;
        Map<String, Object> map = new HashMap<>();
        map.put("type", "azan_download");
        map.put("id", id);
        map.put("progress", pct);
        map.put("done", done);
        map.put("path", path != null ? path : "");
        if (err != null) map.put("errorCode", err);
        mainHandler.post(() -> {
            AzanEventListener active = listener;
            if (active != null) active.onEvent(map);
        });
    }
}
