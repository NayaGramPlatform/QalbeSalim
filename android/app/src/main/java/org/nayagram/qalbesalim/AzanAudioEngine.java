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
import androidx.media3.exoplayer.ExoPlayer;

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
 * Qalbe Salim — Advanced Native Muezzin Adhan Engine (AndroidX Media3)
 * Supports Play/Pause/Stop, Seek, Volume, Repeat, Headphone/Bluetooth Becoming-Noisy pause,
 * Audio Focus coordination with QuranAudioEngine, Lock-Screen Media Controls, offline download,
 * and custom authorized user audio import.
 */
public final class AzanAudioEngine {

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
    private final ExecutorService downloadExec = Executors.newSingleThreadExecutor();
    private final List<String> diagLogs = new ArrayList<>();
    private ExoPlayer player;
    private volatile AzanEventListener listener;
    private volatile String currentId = "";
    private volatile String currentTitle = "Adhan Preview";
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
                int dur = (int) Math.max(0, p.getDuration());
                emitPlayback("playing", pos, dur, null);
                mainHandler.postDelayed(this, 350);
            }
        }
    };

    public AzanAudioEngine(Context context) {
        this.appContext = context.getApplicationContext();
    }

    private void logDiag(String msg) {
        synchronized (diagLogs) {
            diagLogs.add(msg);
            if (diagLogs.size() > 25) diagLogs.remove(0);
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
        player = new ExoPlayer.Builder(appContext)
                .setHandleAudioBecomingNoisy(true)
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
                if (state == Player.STATE_READY) {
                    isPlaying = player.getPlayWhenReady();
                    int pos = (int) Math.max(0, player.getCurrentPosition());
                    int dur = (int) Math.max(0, player.getDuration());
                    emitPlayback(isPlaying ? "playing" : "paused", pos, dur, null);
                    syncMediaNotification(isPlaying, dur, pos);
                    if (isPlaying) {
                        mainHandler.removeCallbacks(progressTick);
                        mainHandler.postDelayed(progressTick, 350);
                    }
                } else if (state == Player.STATE_ENDED) {
                    isPlaying = false;
                    mainHandler.removeCallbacks(progressTick);
                    emitPlayback("completed", 0, (int) Math.max(0, player.getDuration()), null);
                    QuranPlaybackService.stopService(appContext);
                } else if (state == Player.STATE_BUFFERING) {
                    emitPlayback("loading", 0, 0, null);
                }
            }

            @Override
            public void onPlayWhenReadyChanged(boolean playWhenReady, int reason) {
                if (player == null) return;
                if (player.getPlaybackState() == Player.STATE_READY) {
                    isPlaying = playWhenReady;
                    int pos = (int) Math.max(0, player.getCurrentPosition());
                    int dur = (int) Math.max(0, player.getDuration());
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
                isPlaying = false;
                mainHandler.removeCallbacks(progressTick);
                logDiag("Adhan playback error: " + error.getErrorCodeName());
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
                    isOffline ? "Qalbe Salim · Offline Adhan" : "Qalbe Salim · Adhan Stream",
                    playing,
                    durMs,
                    posMs
            );
        } catch (Throwable ignored) {
        }
    }

    public boolean previewAzan(String id, String remoteUrl, String displayTitle) {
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
        // Coordinate cleanly with Quran recitation so two audio streams never collide
        try {
            QuranAudioEngine.getInstance(appContext).pause();
            QalbeReminderReceiver.stopActiveAzan();
        } catch (Throwable ignored) {
        }
        currentId = sid;
        currentTitle = (displayTitle != null && !displayTitle.trim().isEmpty()) ? displayTitle.trim() : "Qalbe Salim Adhan";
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
                int dur = (int) Math.max(0, player.getDuration());
                emitPlayback("paused", pos, dur, null);
                syncMediaNotification(false, dur, pos);
            }
        });
        return true;
    }

    public boolean resume() {
        mainHandler.post(() -> {
            if (player != null && player.getMediaItemCount() > 0) {
                try {
                    QuranAudioEngine.getInstance(appContext).pause();
                } catch (Throwable ignored) {
                }
                player.play();
                isPlaying = true;
                mainHandler.removeCallbacks(progressTick);
                mainHandler.postDelayed(progressTick, 300);
            }
        });
        return true;
    }

    public boolean seekTo(int positionMs) {
        mainHandler.post(() -> {
            if (player != null) {
                long dur = Math.max(0L, player.getDuration());
                long target = Math.max(0L, Math.min(dur > 0 ? dur : positionMs, positionMs));
                player.seekTo(target);
                emitPlayback(isPlaying ? "playing" : "paused", (int) target, (int) dur, null);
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
            QuranPlaybackService.stopService(appContext);
            emitPlayback("stopped", 0, 0, null);
        });
        return true;
    }

    public void stopSilentlyForFocus() {
        mainHandler.post(() -> {
            if (player != null && isPlaying) {
                try {
                    player.pause();
                } catch (Throwable ignored) {
                }
                isPlaying = false;
                mainHandler.removeCallbacks(progressTick);
                emitPlayback("paused", (int) Math.max(0, player.getCurrentPosition()), (int) Math.max(0, player.getDuration()), null);
            }
        });
    }

    public boolean downloadAzan(String id, String remoteUrl) {
        final String sid = safeId(id);
        if (remoteUrl == null || remoteUrl.trim().isEmpty()) return false;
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
            HttpURLConnection conn = null;
            try {
                emitDownload(sid, 2, false, 0L, null);
                URL url = new URL(remoteUrl.trim());
                conn = (HttpURLConnection) url.openConnection();
                conn.setInstanceFollowRedirects(true);
                conn.setConnectTimeout(15000);
                conn.setReadTimeout(25000);
                conn.setRequestProperty("User-Agent", "QalbeSalim/3.6 (Android)");
                int code = conn.getResponseCode();
                if (code < 200 || code >= 300) {
                    logDiag("Download HTTP " + code + " for " + sid);
                    emitDownload(sid, 0, false, 0L, "HTTP_" + code);
                    return;
                }
                long total = conn.getContentLengthLong();
                try (InputStream in = conn.getInputStream();
                     FileOutputStream out = new FileOutputStream(tmp)) {
                    byte[] buf = new byte[16384];
                    long read = 0L;
                    int lastPct = 2;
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
                        }
                    }
                    out.flush();
                }
                if (tmp.length() < 4096L) {
                    //noinspection ResultOfMethodCallIgnored
                    tmp.delete();
                    emitDownload(sid, 0, false, 0L, "INVALID_FILE");
                    return;
                }
                if (target.exists()) {
                    //noinspection ResultOfMethodCallIgnored
                    target.delete();
                }
                if (!tmp.renameTo(target)) {
                    emitDownload(sid, 0, false, 0L, "SAVE_FAILED");
                    return;
                }
                logDiag("Downloaded " + sid + " (" + target.length() + " B)");
                emitDownload(sid, 100, true, target.length(), null);
            } catch (Throwable t) {
                if (tmp.exists()) {
                    //noinspection ResultOfMethodCallIgnored
                    tmp.delete();
                }
                logDiag("Download err " + sid + ": " + t.getMessage());
                emitDownload(sid, 0, false, 0L, isNetworkAvailable() ? "DOWNLOAD_FAILED" : "NO_INTERNET");
            } finally {
                if (conn != null) conn.disconnect();
            }
        });
        return true;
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
        res.put("engine", "AndroidX Media3 ExoPlayer 1.4.1 (BecomingNoisy + AudioFocus)");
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
        AzanEventListener l = listener;
        if (l == null) return;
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
        AzanEventListener l = listener;
        if (l == null) return;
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
