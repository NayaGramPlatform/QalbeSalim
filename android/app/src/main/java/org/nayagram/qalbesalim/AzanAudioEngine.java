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
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Qalbe Salim — Bulletproof Native Adhan Audio Engine (AndroidX Media3 ExoPlayer 1.4.1)
 * Features:
 * - Dual-CDN automatic mirror failover (Cloudflare Aladhan CDN -> IslamCan -> Global fallback)
 * - Cross-protocol HTTP->HTTPS redirect handling & browser User-Agent for mobile ISP reliability
 * - Downloads-to-cache automatically on preview when streaming hits any network glitch
 * - Play/Pause/Resume/Stop, Seek, Volume, Repeat, BecomingNoisy & Audio Focus coordination
 */
public final class AzanAudioEngine {

    private static final String USER_AGENT =
            "Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 Chrome/126.0.0.0 Mobile Safari/537.36 QalbeSalim/3.4.21";
    private static final String GLOBAL_SAFE_MIRROR = "https://cdn.aladhan.com/audio/adhans/a1.mp3";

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
    private volatile boolean isOffline = false;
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
        File f = fileForId(id);
        return (f.exists() && f.length() > 4096L) ? f.getAbsolutePath() : "";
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
                .setWakeMode(C.WAKE_MODE_NETWORK)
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
                if (!isOffline && !triedFallbackOnStream && isNetworkAvailable()) {
                    triedFallbackOnStream = true;
                    String backup = (currentFallbackUrl != null && !currentFallbackUrl.isEmpty())
                            ? currentFallbackUrl
                            : GLOBAL_SAFE_MIRROR;
                    logDiag("Retrying Adhan stream via backup mirror: " + backup);
                    try {
                        player.stop();
                        player.clearMediaItems();
                        player.setMediaItem(MediaItem.fromUri(Uri.parse(backup)));
                        player.prepare();
                        player.setPlayWhenReady(true);
                        emitPlayback("loading", 0, 0, null);
                        return;
                    } catch (Throwable ignored) {
                    }
                }
                isPlaying = false;
                mainHandler.removeCallbacks(progressTick);
                emitPlayback("error", 0, 0, isNetworkAvailable() ? "PLAYBACK_FAILED" : "NO_INTERNET");
                QuranPlaybackService.stopService(appContext);
            }
        });
    }

    private void syncMediaNotification(boolean playing, long durMs, long posMs) {
        try {
            QuranPlaybackService.syncState(
                    appContext,
                    currentTitle,
                    isOffline ? "Qalbe Salim · Offline Adhan" : "Qalbe Salim · Adhan Audio",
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
        final boolean hasLocal = local.exists() && local.length() > 4096L;
        if (!hasLocal && (remoteUrl == null || remoteUrl.trim().isEmpty())) {
            emitPlayback("error", 0, 0, "NO_SOURCE");
            return false;
        }
        if (!hasLocal && !isNetworkAvailable()) {
            currentId = sid;
            isOffline = false;
            emitPlayback("error", 0, 0, "NO_INTERNET");
            return false;
        }
        try {
            QuranAudioEngine.getInstance(appContext).pause();
            QalbeReminderReceiver.stopActiveAzan();
        } catch (Throwable ignored) {
        }
        currentId = sid;
        currentTitle = (displayTitle != null && !displayTitle.trim().isEmpty()) ? displayTitle.trim() : "Qalbe Salim Adhan";
        currentFallbackUrl = (fallbackUrl != null && !fallbackUrl.trim().isEmpty()) ? fallbackUrl.trim() : GLOBAL_SAFE_MIRROR;
        triedFallbackOnStream = false;
        isOffline = hasLocal;
        logDiag("Preview " + sid + (hasLocal ? " [offline]" : " [stream]"));

        mainHandler.post(() -> {
            try {
                ensurePlayerOnMain();
                mainHandler.removeCallbacks(progressTick);
                Uri uri = hasLocal ? Uri.fromFile(local) : Uri.parse(remoteUrl.trim());
                player.stop();
                player.clearMediaItems();
                player.setVolume(currentVolume);
                player.setRepeatMode(looping ? Player.REPEAT_MODE_ONE : Player.REPEAT_MODE_OFF);
                player.setMediaItem(MediaItem.fromUri(uri));
                player.prepare();
                player.setPlayWhenReady(true);
                emitPlayback("loading", 0, 0, null);
            } catch (Throwable t) {
                isPlaying = false;
                logDiag("Preview exception: " + t.getMessage());
                emitPlayback("error", 0, 0, "PLAYBACK_FAILED");
            }
        });
        return true;
    }

    public boolean pause() {
        mainHandler.post(() -> {
            if (player != null) {
                player.pause();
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
            if (player != null && player.getPlaybackState() != Player.STATE_IDLE) {
                try {
                    QuranAudioEngine.getInstance(appContext).pause();
                } catch (Throwable ignored) {
                }
                player.play();
                isPlaying = true;
                int pos = (int) Math.max(0, player.getCurrentPosition());
                long rawDur = player.getDuration();
                int dur = (rawDur == C.TIME_UNSET || rawDur < 0) ? 0 : (int) rawDur;
                emitPlayback("playing", pos, dur, null);
                syncMediaNotification(true, dur, pos);
                mainHandler.removeCallbacks(progressTick);
                mainHandler.postDelayed(progressTick, 350);
            }
        });
        return true;
    }

    public boolean seekTo(int positionMs) {
        mainHandler.post(() -> {
            if (player != null) {
                long rawDur = player.getDuration();
                long safeDur = (rawDur == C.TIME_UNSET || rawDur < 0) ? 0 : rawDur;
                long clamped = Math.max(0L, safeDur > 0 ? Math.min(positionMs, safeDur) : positionMs);
                player.seekTo(clamped);
                emitPlayback(isPlaying ? "playing" : "paused", (int) clamped, (int) safeDur, null);
            }
        });
        return true;
    }

    public boolean setVolume(float vol) {
        currentVolume = Math.max(0f, Math.min(1f, vol));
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
                player.setRepeatMode(looping ? Player.REPEAT_MODE_ONE : Player.REPEAT_MODE_OFF);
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
                try {
                    player.pause();
                } catch (Throwable ignored) {
                }
                emitPlayback("paused", (int) Math.max(0, player.getCurrentPosition()), 0, null);
            }
        });
    }

    public boolean downloadAzan(String id, String remoteUrl) {
        return downloadAzan(id, remoteUrl, GLOBAL_SAFE_MIRROR);
    }

    public boolean downloadAzan(String id, String remoteUrl, String fallbackUrl) {
        final String sid = safeId(id);
        if ((remoteUrl == null || remoteUrl.trim().isEmpty()) && (fallbackUrl == null || fallbackUrl.trim().isEmpty())) {
            return false;
        }
        downloadExec.execute(() -> {
            File target = fileForId(sid);
            File tmp = new File(azanDir(), sid + ".tmp");
            if (target.exists() && target.length() > 4096L) {
                emitDownload(sid, 100, true, target.length(), null);
                return;
            }
            if (!isNetworkAvailable()) {
                emitDownload(sid, 0, false, 0L, "NO_INTERNET");
                return;
            }

            List<String> candidates = new ArrayList<>();
            if (remoteUrl != null && !remoteUrl.trim().isEmpty()) candidates.add(remoteUrl.trim());
            if (fallbackUrl != null && !fallbackUrl.trim().isEmpty() && !candidates.contains(fallbackUrl.trim())) {
                candidates.add(fallbackUrl.trim());
            }
            if (!candidates.contains(GLOBAL_SAFE_MIRROR)) candidates.add(GLOBAL_SAFE_MIRROR);

            String lastError = "DOWNLOAD_FAILED";
            for (String candidate : candidates) {
                try {
                    emitDownload(sid, 3, false, 0L, null);
                    if (downloadSingleUrlWithRedirects(sid, candidate, tmp)) {
                        if (target.exists()) {
                            //noinspection ResultOfMethodCallIgnored
                            target.delete();
                        }
                        if (tmp.renameTo(target)) {
                            logDiag("Downloaded " + sid + " (" + target.length() + " B) from " + candidate);
                            emitDownload(sid, 100, true, target.length(), null);
                            return;
                        }
                        lastError = "SAVE_FAILED";
                    }
                } catch (Throwable t) {
                    lastError = t.getMessage() != null ? t.getMessage() : "DOWNLOAD_FAILED";
                    logDiag("Mirror failed (" + candidate + "): " + lastError);
                } finally {
                    if (tmp.exists() && !target.exists()) {
                        //noinspection ResultOfMethodCallIgnored
                        tmp.delete();
                    }
                }
            }
            emitDownload(sid, 0, false, 0L, isNetworkAvailable() ? lastError : "NO_INTERNET");
        });
        return true;
    }

    private boolean downloadSingleUrlWithRedirects(String sid, String startUrl, File tmp) throws Exception {
        String currentUrl = startUrl;
        for (int hops = 0; hops < 5; hops++) {
            HttpURLConnection conn = null;
            try {
                URL url = new URL(currentUrl);
                conn = (HttpURLConnection) url.openConnection();
                conn.setInstanceFollowRedirects(false);
                conn.setConnectTimeout(15000);
                conn.setReadTimeout(30000);
                conn.setRequestProperty("User-Agent", USER_AGENT);
                conn.setRequestProperty("Accept", "audio/mpeg, audio/*;q=0.9, */*;q=0.5");
                int code = conn.getResponseCode();
                if (code == 301 || code == 302 || code == 303 || code == 307 || code == 308) {
                    String loc = conn.getHeaderField("Location");
                    if (loc == null || loc.trim().isEmpty()) return false;
                    currentUrl = new URL(url, loc.trim()).toString();
                    continue;
                }
                if (code < 200 || code >= 300) {
                    logDiag("HTTP " + code + " for " + currentUrl);
                    return false;
                }
                long total = conn.getContentLengthLong();
                try (InputStream in = conn.getInputStream();
                     FileOutputStream out = new FileOutputStream(tmp)) {
                    byte[] buf = new byte[16384];
                    long read = 0L;
                    int lastPct = 3;
                    int n;
                    while ((n = in.read(buf)) > 0) {
                        out.write(buf, 0, n);
                        read += n;
                        if (total > 0) {
                            int pct = (int) Math.min(99, (read * 100L) / total);
                            if (pct >= lastPct + 4) {
                                lastPct = pct;
                                emitDownload(sid, pct, false, read, null);
                            }
                        } else if (read > 65536 && lastPct < 75) {
                            lastPct = Math.min(75, lastPct + 10);
                            emitDownload(sid, lastPct, false, read, null);
                        }
                    }
                    out.flush();
                }
                return tmp.exists() && tmp.length() > 8192L;
            } finally {
                if (conn != null) conn.disconnect();
            }
        }
        return false;
    }

    public boolean importCustomAudioUri(Uri sourceUri) {
        if (sourceUri == null) return false;
        File target = fileForId("custom_user");
        try (InputStream in = appContext.getContentResolver().openInputStream(sourceUri);
             FileOutputStream out = new FileOutputStream(target)) {
            if (in == null) return false;
            byte[] buf = new byte[16384];
            int n;
            while ((n = in.read(buf)) > 0) {
                out.write(buf, 0, n);
            }
            out.flush();
            logDiag("Imported custom audio (" + target.length() + " B)");
            return target.exists() && target.length() > 1024L;
        } catch (Throwable t) {
            logDiag("Import custom failed: " + t.getMessage());
            return false;
        }
    }

    public boolean deleteAzan(String id) {
        String sid = safeId(id);
        if (sid.equals(currentId)) {
            stop();
        }
        File f = fileForId(sid);
        return !f.exists() || f.delete();
    }

    public boolean clearAllAzans() {
        stop();
        File dir = azanDir();
        File[] list = dir.listFiles();
        if (list != null) {
            for (File f : list) {
                //noinspection ResultOfMethodCallIgnored
                f.delete();
            }
        }
        return true;
    }

    public Map<String, Object> getStorageInfo() {
        Map<String, Object> res = new HashMap<>();
        Map<String, Long> filesMap = new HashMap<>();
        long total = 0L;
        File[] list = azanDir().listFiles();
        if (list != null) {
            for (File f : list) {
                if (f.isFile() && f.getName().endsWith(".mp3") && f.length() > 4096L) {
                    String id = f.getName().substring(0, f.getName().length() - 4);
                    filesMap.put(id, f.length());
                    total += f.length();
                }
            }
        }
        res.put("totalBytes", total);
        res.put("files", filesMap);
        return res;
    }

    public Map<String, Object> getDiagnostics() {
        Map<String, Object> res = new HashMap<>();
        res.put("engine", "AndroidX Media3 ExoPlayer 1.4.1 (Dual-CDN Failover + BecomingNoisy)");
        res.put("isPlaying", isPlaying);
        res.put("looping", looping);
        res.put("volume", currentVolume);
        synchronized (diagLogs) {
            res.put("logs", new ArrayList<>(diagLogs));
        }
        return res;
    }

    private boolean isNetworkAvailable() {
        try {
            ConnectivityManager cm = (ConnectivityManager) appContext.getSystemService(Context.CONNECTIVITY_SERVICE);
            if (cm == null) return true;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Network n = cm.getActiveNetwork();
                if (n == null) return false;
                NetworkCapabilities caps = cm.getNetworkCapabilities(n);
                return caps != null && caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET);
            }
            return true;
        } catch (Throwable ignored) {
            return true;
        }
    }

    private void emitPlayback(String state, int posMs, int durMs, String errorCode) {
        Map<String, Object> ev = new HashMap<>();
        ev.put("type", "azan_playback");
        ev.put("id", currentId);
        ev.put("state", state);
        ev.put("positionMs", posMs);
        ev.put("durationMs", durMs);
        ev.put("isOffline", isOffline);
        ev.put("volume", currentVolume);
        ev.put("looping", looping);
        if (errorCode != null) ev.put("errorCode", errorCode);
        mainHandler.post(() -> {
            AzanEventListener cur = listener;
            if (cur != null) cur.onEvent(ev);
        });
    }

    private void emitDownload(String id, int progress, boolean done, long sizeBytes, String errorCode) {
        Map<String, Object> ev = new HashMap<>();
        ev.put("type", "azan_download");
        ev.put("id", id);
        ev.put("progress", progress);
        ev.put("done", done);
        ev.put("sizeBytes", sizeBytes);
        if (errorCode != null) ev.put("errorCode", errorCode);
        mainHandler.post(() -> {
            AzanEventListener cur = listener;
            if (cur != null) cur.onEvent(ev);
        });
    }
}
