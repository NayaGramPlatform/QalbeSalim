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
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Qalbe Salim — Native Famous Muezzin Azan Engine (AndroidX Media3)
 * Handles streaming preview, true offline MP3 download with progress, custom user audio import,
 * and local storage management inside private app storage.
 */
public final class AzanAudioEngine {

    public interface AzanEventListener {
        void onEvent(Map<String, Object> event);
    }

    private final Context appContext;
    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private final ExecutorService downloadExec = Executors.newSingleThreadExecutor();
    private ExoPlayer player;
    private volatile AzanEventListener listener;
    private volatile String currentId = "";
    private volatile boolean isPlaying = false;
    private volatile boolean isOffline = false;

    private final Runnable progressTick = new Runnable() {
        @Override
        public void run() {
            ExoPlayer p = player;
            if (p != null && isPlaying) {
                emitPlayback("playing", (int) Math.max(0, p.getCurrentPosition()), (int) Math.max(0, p.getDuration()), null);
                mainHandler.postDelayed(this, 400);
            }
        }
    };

    public AzanAudioEngine(Context context) {
        this.appContext = context.getApplicationContext();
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
        if (id == null || id.trim().isEmpty()) return "makkah_mulla";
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
        player = new ExoPlayer.Builder(appContext).build();
        AudioAttributes attrs = new AudioAttributes.Builder()
                .setUsage(C.USAGE_MEDIA)
                .setContentType(C.AUDIO_CONTENT_TYPE_MUSIC)
                .build();
        player.setAudioAttributes(attrs, true);
        player.addListener(new Player.Listener() {
            @Override
            public void onPlaybackStateChanged(int state) {
                if (state == Player.STATE_READY) {
                    isPlaying = player.getPlayWhenReady();
                    int pos = (int) Math.max(0, player.getCurrentPosition());
                    int dur = (int) Math.max(0, player.getDuration());
                    emitPlayback(isPlaying ? "playing" : "paused", pos, dur, null);
                    if (isPlaying) {
                        mainHandler.removeCallbacks(progressTick);
                        mainHandler.postDelayed(progressTick, 350);
                    }
                } else if (state == Player.STATE_ENDED) {
                    isPlaying = false;
                    mainHandler.removeCallbacks(progressTick);
                    emitPlayback("completed", 0, (int) Math.max(0, player.getDuration()), null);
                } else if (state == Player.STATE_BUFFERING) {
                    emitPlayback("loading", 0, 0, null);
                }
            }

            @Override
            public void onPlayerError(@NonNull PlaybackException error) {
                isPlaying = false;
                mainHandler.removeCallbacks(progressTick);
                emitPlayback("error", 0, 0, isNetworkAvailable() ? "PLAYBACK_FAILED" : "NO_INTERNET");
            }
        });
    }

    public boolean previewAzan(String id, String remoteUrl) {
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
        currentId = sid;
        isOffline = hasLocal;
        mainHandler.post(() -> {
            try {
                ensurePlayerOnMain();
                mainHandler.removeCallbacks(progressTick);
                Uri uri = hasLocal ? Uri.fromFile(local) : Uri.parse(remoteUrl.trim());
                player.stop();
                player.clearMediaItems();
                player.setMediaItem(MediaItem.fromUri(uri));
                player.prepare();
                player.setPlayWhenReady(true);
                emitPlayback("loading", 0, 0, null);
            } catch (Throwable t) {
                isPlaying = false;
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
                emitPlayback("paused", (int) Math.max(0, player.getCurrentPosition()), (int) Math.max(0, player.getDuration()), null);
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
        });
        return true;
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
                conn.setRequestProperty("User-Agent", "QalbeSalim/3.5 (Android)");
                int code = conn.getResponseCode();
                if (code < 200 || code >= 300) {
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
                emitDownload(sid, 100, true, target.length(), null);
            } catch (Throwable t) {
                if (tmp.exists()) {
                    //noinspection ResultOfMethodCallIgnored
                    tmp.delete();
                }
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
            return target.exists() && target.length() > 1024L;
        } catch (Throwable t) {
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

    public void release() {
        mainHandler.post(() -> {
            mainHandler.removeCallbacks(progressTick);
            if (player != null) {
                try {
                    player.release();
                } catch (Throwable ignored) {
                }
                player = null;
            }
        });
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
