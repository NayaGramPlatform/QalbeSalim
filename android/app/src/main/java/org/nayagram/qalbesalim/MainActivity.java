package org.nayagram.qalbesalim;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;

import androidx.annotation.NonNull;
import androidx.core.view.WindowCompat;

import java.util.HashMap;
import java.util.Map;

import io.flutter.embedding.android.FlutterFragmentActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterFragmentActivity {
    private static final String METHOD_CHANNEL = "org.nayagram.qalbesalim/native";
    private static final String COMPASS_CHANNEL = "org.nayagram.qalbesalim/compass";
    private static final String QURAN_AUDIO_CHANNEL = "org.nayagram.qalbesalim/quran_audio";
    private static final String NOTIF_TAP_CHANNEL = "org.nayagram.qalbesalim/notification_taps";
    private static final String AZAN_AUDIO_CHANNEL = "org.nayagram.qalbesalim/azan_audio";
    private static final int REQ_PICK_CUSTOM_AZAN = 8842;

    private QalbeNativeEngine nativeEngine;
    private QuranAudioEngine quranAudioEngine;
    private AzanAudioEngine azanAudioEngine;
    private EventChannel.EventSink activeAzanSink;
    private MethodChannel.Result pendingAzanPickResult;
    private volatile EventChannel.EventSink activeCompassSink;
    private volatile EventChannel.EventSink activeAudioSink;
    private volatile EventChannel.EventSink activeNotifSink;
    private volatile Map<String, Object> pendingNotificationPayload;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        WindowCompat.setDecorFitsSystemWindows(getWindow(), false);
        captureNotificationIntent(getIntent(), false);
    }

    @Override
    protected void onNewIntent(@NonNull Intent intent) {
        super.onNewIntent(intent);
        setIntent(intent);
        captureNotificationIntent(intent, true);
    }

    private void captureNotificationIntent(Intent intent, boolean dispatchLive) {
        if (intent == null) return;
        String route = intent.getStringExtra(QalbeReminderReceiver.EXTRA_ROUTE);
        String title = intent.getStringExtra(QalbeReminderReceiver.EXTRA_TITLE);
        String body = intent.getStringExtra(QalbeReminderReceiver.EXTRA_BODY);
        if ((route == null || route.isEmpty()) && (title == null || title.isEmpty())) {
            return;
        }
        Map<String, Object> payload = new HashMap<>();
        payload.put("id", intent.getIntExtra(QalbeReminderReceiver.EXTRA_ID, 2001));
        payload.put("title", title != null ? title : "Qalbe Salim");
        payload.put("body", body != null ? body : "");
        payload.put("timeMs", intent.getLongExtra(QalbeReminderReceiver.EXTRA_TIME_MS, System.currentTimeMillis()));
        payload.put("route", route != null ? route : "reminder_detail");

        if (dispatchLive && activeNotifSink != null && !isFinishing() && !isDestroyed()) {
            runOnUiThread(() -> {
                EventChannel.EventSink sink = activeNotifSink;
                if (sink != null) {
                    try {
                        sink.success(payload);
                        return;
                    } catch (Throwable ignored) {
                    }
                }
                pendingNotificationPayload = payload;
            });
        } else {
            pendingNotificationPayload = payload;
        }
    }

    private void attachCompassStream(EventChannel.EventSink events) {
        if (nativeEngine == null || events == null) return;
        nativeEngine.startCompass(degrees -> runOnUiThread(() -> {
            EventChannel.EventSink sink = activeCompassSink;
            if (sink == events && sink != null && !isFinishing() && !isDestroyed()) {
                try {
                    sink.success(degrees);
                } catch (Throwable ignored) {
                }
            }
        }));
    }

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        nativeEngine = new QalbeNativeEngine(this);
        quranAudioEngine = QuranAudioEngine.getInstance(this);
        azanAudioEngine = AzanAudioEngine.getInstance(this);

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), METHOD_CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    try {
                        switch (call.method) {
                            case "vibratePattern": {
                                String pattern = call.argument("pattern");
                                result.success(nativeEngine.triggerHapticPattern(pattern));
                                break;
                            }
                            case "playSound": {
                                String type = call.argument("type");
                                result.success(nativeEngine.playSound(type));
                                break;
                            }
                            case "setSoundEnabled": {
                                Boolean enabled = call.argument("enabled");
                                nativeEngine.setSoundEnabled(enabled == null || enabled);
                                result.success(true);
                                break;
                            }
                            case "setSoundVolume": {
                                Number vol = call.argument("volume");
                                nativeEngine.setSoundVolume(vol != null ? vol.floatValue() : 0.85f);
                                result.success(true);
                                break;
                            }
                            case "setAppLocale": {
                                String locale = call.argument("locale");
                                result.success(nativeEngine.setAppLocale(locale));
                                break;
                            }
                            case "getInitialNotificationPayload": {
                                Map<String, Object> p = pendingNotificationPayload;
                                pendingNotificationPayload = null;
                                result.success(p);
                                break;
                            }
                            case "quranPlayAyah": {
                                String reciter = call.argument("reciterId");
                                Number surah = call.argument("surah");
                                Number ayah = call.argument("ayah");
                                String surahTitle = call.argument("surahTitle");
                                String reciterTitle = call.argument("reciterTitle");
                                Number speed = call.argument("speed");
                                Number vol = call.argument("volume");
                                result.success(quranAudioEngine.playAyah(
                                        reciter,
                                        surah != null ? surah.intValue() : 1,
                                        ayah != null ? ayah.intValue() : 1,
                                        surahTitle,
                                        reciterTitle,
                                        speed != null ? speed.floatValue() : 1.0f,
                                        vol != null ? vol.floatValue() : 1.0f
                                ));
                                break;
                            }
                            case "quranPause": {
                                result.success(quranAudioEngine.pause());
                                break;
                            }
                            case "quranResume": {
                                result.success(quranAudioEngine.resume());
                                break;
                            }
                            case "quranStop": {
                                result.success(quranAudioEngine.stop());
                                break;
                            }
                            case "quranSeekTo": {
                                Number pos = call.argument("positionMs");
                                result.success(quranAudioEngine.seekTo(pos != null ? pos.intValue() : 0));
                                break;
                            }
                            case "quranSeekRelative": {
                                Number delta = call.argument("deltaMs");
                                result.success(quranAudioEngine.seekRelative(delta != null ? delta.intValue() : 0));
                                break;
                            }
                            case "quranSetSpeed": {
                                Number speed = call.argument("speed");
                                result.success(quranAudioEngine.setSpeed(speed != null ? speed.floatValue() : 1.0f));
                                break;
                            }
                            case "quranSetVolume": {
                                Number vol = call.argument("volume");
                                result.success(quranAudioEngine.setVolume(vol != null ? vol.floatValue() : 1.0f));
                                break;
                            }
                            case "quranSetSleepTimer": {
                                Number minutes = call.argument("minutes");
                                result.success(quranAudioEngine.setSleepTimerMinutes(minutes != null ? minutes.intValue() : 0));
                                break;
                            }
                            case "quranGetDiagnostics": {
                                result.success(quranAudioEngine.getDiagnostics());
                                break;
                            }
                            case "quranDownloadSurah": {
                                String reciter = call.argument("reciterId");
                                Number surah = call.argument("surah");
                                Number totalAyahs = call.argument("totalAyahs");
                                result.success(quranAudioEngine.downloadSurah(
                                        reciter,
                                        surah != null ? surah.intValue() : 1,
                                        totalAyahs != null ? totalAyahs.intValue() : 7
                                ));
                                break;
                            }
                            case "quranCancelDownload": {
                                result.success(quranAudioEngine.cancelSurahDownload());
                                break;
                            }
                            case "quranGetSurahStatus": {
                                String reciter = call.argument("reciterId");
                                Number surah = call.argument("surah");
                                Number totalAyahs = call.argument("totalAyahs");
                                result.success(quranAudioEngine.getSurahAudioStatus(
                                        reciter,
                                        surah != null ? surah.intValue() : 1,
                                        totalAyahs != null ? totalAyahs.intValue() : 7
                                ));
                                break;
                            }
                            case "quranDeleteSurah": {
                                String reciter = call.argument("reciterId");
                                Number surah = call.argument("surah");
                                Number totalAyahs = call.argument("totalAyahs");
                                result.success(quranAudioEngine.deleteSurahAudio(
                                        reciter,
                                        surah != null ? surah.intValue() : 1,
                                        totalAyahs != null ? totalAyahs.intValue() : 7
                                ));
                                break;
                            }
                            case "quranGetCachedSurahs": {
                                String reciterId = call.argument("reciterId");
                                result.success(quranAudioEngine.getCachedSurahNumbers(reciterId));
                                break;
                            }
                            case "quranGetTotalCacheBytes": {
                                result.success(quranAudioEngine.getTotalAudioCacheBytes());
                                break;
                            }
                            case "setScreenSecure": {
                                Boolean enabled = call.argument("enabled");
                                result.success(nativeEngine.setScreenSecure(enabled != null && enabled));
                                break;
                            }
                            case "getQiblaBearing": {
                                Number lat = call.argument("lat");
                                Number lon = call.argument("lon");
                                double dLat = lat != null ? lat.doubleValue() : 23.8103;
                                double dLon = lon != null ? lon.doubleValue() : 90.4125;
                                nativeEngine.updateDeclination(dLat, dLon);
                                result.success(nativeEngine.computeQiblaBearing(dLat, dLon));
                                break;
                            }
                            case "getCompassDiagnostics": {
                                result.success(nativeEngine.getCompassDiagnostics());
                                break;
                            }
                            case "showLocalNotification": {
                                String title = call.argument("title");
                                String body = call.argument("body");
                                String route = call.argument("route");
                                String channelId = call.argument("channelId");
                                result.success(nativeEngine.showLocalNotification(title, body, route, channelId));
                                break;
                            }
                            case "scheduleDailyReminder": {
                                Number id = call.argument("id");
                                Number hour = call.argument("hour");
                                Number minute = call.argument("minute");
                                String title = call.argument("title");
                                String body = call.argument("body");
                                String route = call.argument("route");
                                String azanPath = call.argument("azanPath");
                                String channelId = call.argument("channelId");
                                String mode = call.argument("mode");
                                Number dayOfWeek = call.argument("dayOfWeek");
                                result.success(nativeEngine.scheduleDailyReminder(
                                        id != null ? id.intValue() : 2001,
                                        hour != null ? hour.intValue() : 5,
                                        minute != null ? minute.intValue() : 0,
                                        title,
                                        body,
                                        route,
                                        azanPath,
                                        channelId,
                                        mode,
                                        dayOfWeek != null ? dayOfWeek.intValue() : 0
                                ));
                                break;
                            }
                            case "detectCoarseLocation": {
                                result.success(nativeEngine.detectCoarseLocation());
                                break;
                            }
                            case "getDeviceReliabilityInfo": {
                                result.success(nativeEngine.getDeviceReliabilityInfo());
                                break;
                            }
                            case "openBatteryOptimizationSettings": {
                                result.success(nativeEngine.openBatteryOptimizationSettings());
                                break;
                            }
                            case "openAppNotificationSettings": {
                                result.success(nativeEngine.openAppNotificationSettings());
                                break;
                            }
                            case "openExternalUrl": {
                                String url = call.argument("url");
                                result.success(nativeEngine.openExternalUrl(url));
                                break;
                            }
                            case "sharePlainText": {
                                String text = call.argument("text");
                                String subject = call.argument("subject");
                                result.success(nativeEngine.sharePlainText(text, subject));
                                break;
                            }
                            case "cancelReminder": {
                                Number id = call.argument("id");
                                result.success(nativeEngine.cancelReminder(id != null ? id.intValue() : 2001));
                                break;
                            }
                            case "getEngineInfo": {
                                result.success(nativeEngine.getEngineInfo());
                                break;
                            }
                            case "quranClearAllCache": {
                                result.success(quranAudioEngine.clearAllAudioCache());
                                break;
                            }
                            case "azanPreview": {
                                String id = call.argument("id");
                                String url = call.argument("url");
                                String fallbackUrl = call.argument("fallbackUrl");
                                String title = call.argument("title");
                                result.success(azanAudioEngine.previewAzan(id, url, fallbackUrl, title));
                                break;
                            }
                            case "azanPause": {
                                result.success(azanAudioEngine.pause());
                                break;
                            }
                            case "azanResume": {
                                result.success(azanAudioEngine.resume());
                                break;
                            }
                            case "azanSeekTo": {
                                Number pos = call.argument("positionMs");
                                result.success(azanAudioEngine.seekTo(pos != null ? pos.intValue() : 0));
                                break;
                            }
                            case "azanSetVolume": {
                                Number vol = call.argument("volume");
                                result.success(azanAudioEngine.setVolume(vol != null ? vol.floatValue() : 1.0f));
                                break;
                            }
                            case "azanSetLooping": {
                                Boolean loop = call.argument("loop");
                                result.success(azanAudioEngine.setLooping(loop != null && loop));
                                break;
                            }
                            case "azanGetDiagnostics": {
                                result.success(azanAudioEngine.getDiagnostics());
                                break;
                            }
                            case "azanStop": {
                                QalbeReminderReceiver.stopActiveAzan();
                                result.success(azanAudioEngine.stop());
                                break;
                            }
                            case "azanDownload": {
                                String id = call.argument("id");
                                String url = call.argument("url");
                                String fallbackUrl = call.argument("fallbackUrl");
                                result.success(azanAudioEngine.downloadAzan(id, url, fallbackUrl));
                                break;
                            }
                            case "azanDelete": {
                                String id = call.argument("id");
                                result.success(azanAudioEngine.deleteAzan(id));
                                break;
                            }
                            case "azanClearAll": {
                                result.success(azanAudioEngine.clearAllAzans());
                                break;
                            }
                            case "azanGetStorageInfo": {
                                result.success(azanAudioEngine.getStorageInfo());
                                break;
                            }
                            case "azanGetLocalPath": {
                                String id = call.argument("id");
                                result.success(azanAudioEngine.getLocalPathIfDownloaded(id));
                                break;
                            }
                            case "azanPickCustomAudio": {
                                try {
                                    pendingAzanPickResult = result;
                                    Intent pick = new Intent(Intent.ACTION_OPEN_DOCUMENT);
                                    pick.addCategory(Intent.CATEGORY_OPENABLE);
                                    pick.setType("audio/*");
                                    startActivityForResult(pick, REQ_PICK_CUSTOM_AZAN);
                                } catch (Throwable e) {
                                    pendingAzanPickResult = null;
                                    result.success(false);
                                }
                                break;
                            }
                            case "syncHomeWidget": {
                                QalbeSalimWidgetProvider.saveWidgetData(
                                        this,
                                        call.argument("brand"),
                                        call.argument("subtitle"),
                                        call.argument("nextLabel"),
                                        call.argument("nextName"),
                                        call.argument("nextTime"),
                                        call.argument("fajrL"), call.argument("fajrT"),
                                        call.argument("dhuhrL"), call.argument("dhuhrT"),
                                        call.argument("asrL"), call.argument("asrT"),
                                        call.argument("maghribL"), call.argument("maghribT"),
                                        call.argument("ishaL"), call.argument("ishaT")
                                );
                                result.success(true);
                                break;
                            }
                            case "pinHomeWidget": {
                                result.success(QalbeSalimWidgetProvider.requestPinWidget(this, call.argument("type")));
                                break;
                            }
                            default:
                                result.notImplemented();
                                break;
                        }
                    } catch (Throwable t) {
                        try {
                            result.success(false);
                        } catch (Throwable ignored) {
                        }
                    }
                });

        new EventChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), COMPASS_CHANNEL)
                .setStreamHandler(new EventChannel.StreamHandler() {
                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        activeCompassSink = events;
                        attachCompassStream(events);
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        activeCompassSink = null;
                        if (nativeEngine != null) {
                            nativeEngine.stopCompass();
                        }
                    }
                });

        new EventChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), QURAN_AUDIO_CHANNEL)
                .setStreamHandler(new EventChannel.StreamHandler() {
                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        activeAudioSink = events;
                        if (quranAudioEngine != null) {
                            quranAudioEngine.setEventListener(ev -> {
                                EventChannel.EventSink sink = activeAudioSink;
                                if (sink == events && sink != null && !isFinishing() && !isDestroyed()) {
                                    try {
                                        sink.success(ev);
                                    } catch (Throwable ignored) {
                                    }
                                }
                            });
                        }
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        activeAudioSink = null;
                        if (quranAudioEngine != null) {
                            quranAudioEngine.detachUiListener();
                        }
                    }
                });

        new EventChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), NOTIF_TAP_CHANNEL)
                .setStreamHandler(new EventChannel.StreamHandler() {
                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        activeNotifSink = events;
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        activeNotifSink = null;
                    }
                });

        new EventChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), AZAN_AUDIO_CHANNEL)
                .setStreamHandler(new EventChannel.StreamHandler() {
                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        activeAzanSink = events;
                        if (azanAudioEngine != null) {
                            azanAudioEngine.setEventListener(ev -> {
                                EventChannel.EventSink sink = activeAzanSink;
                                if (sink == events && sink != null && !isFinishing() && !isDestroyed()) {
                                    try {
                                        sink.success(ev);
                                    } catch (Throwable ignored) {
                                    }
                                }
                            });
                        }
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        activeAzanSink = null;
                        if (azanAudioEngine != null) {
                            azanAudioEngine.detachUiListener();
                        }
                    }
                });
    }

    @Override
    protected void onPause() {
        super.onPause();
        if (nativeEngine != null) {
            nativeEngine.stopCompass();
        }
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (activeCompassSink != null) {
            attachCompassStream(activeCompassSink);
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode == REQ_PICK_CUSTOM_AZAN) {
            MethodChannel.Result res = pendingAzanPickResult;
            pendingAzanPickResult = null;
            boolean ok = false;
            if (resultCode == Activity.RESULT_OK && data != null && data.getData() != null && azanAudioEngine != null) {
                Uri uri = data.getData();
                ok = azanAudioEngine.importCustomAudioUri(uri);
            }
            if (res != null) {
                try {
                    res.success(ok);
                } catch (Throwable ignored) {
                }
            }
            return;
        }
        super.onActivityResult(requestCode, resultCode, data);
    }

    @Override
    protected void onDestroy() {
        activeCompassSink = null;
        activeNotifSink = null;
        if (nativeEngine != null) {
            nativeEngine.shutdown();
        }
        activeAudioSink = null;
        // Preserve background Quran & Adhan playback when Foreground Service is active; only detach UI listeners.
        if (quranAudioEngine != null) {
            quranAudioEngine.detachUiListener();
        }
        activeAzanSink = null;
        if (azanAudioEngine != null) {
            azanAudioEngine.detachUiListener();
        }
        super.onDestroy();
    }
}
