package org.nayagram.qalbesalim;

import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterFragmentActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterFragmentActivity {
    private static final String METHOD_CHANNEL = "org.nayagram.qalbesalim/native";
    private static final String COMPASS_CHANNEL = "org.nayagram.qalbesalim/compass";
    private QalbeNativeEngine nativeEngine;
    private volatile EventChannel.EventSink activeCompassSink;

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
                            case "setScreenSecure": {
                                Boolean enabled = call.argument("enabled");
                                result.success(nativeEngine.setScreenSecure(Boolean.TRUE.equals(enabled)));
                                break;
                            }
                            case "getQiblaBearing": {
                                Number lat = call.argument("lat");
                                Number lon = call.argument("lon");
                                double latVal = lat != null ? lat.doubleValue() : 23.8103;
                                double lonVal = lon != null ? lon.doubleValue() : 90.4125;
                                result.success(nativeEngine.computeQiblaBearing(latVal, lonVal));
                                break;
                            }
                            case "getCompassDiagnostics": {
                                result.success(nativeEngine.getCompassDiagnostics());
                                break;
                            }
                            case "showLocalNotification": {
                                String title = call.argument("title");
                                String body = call.argument("body");
                                result.success(nativeEngine.showLocalNotification(title, body));
                                break;
                            }
                            case "scheduleDailyReminder": {
                                Number id = call.argument("id");
                                Number hour = call.argument("hour");
                                Number minute = call.argument("minute");
                                String title = call.argument("title");
                                String body = call.argument("body");
                                result.success(nativeEngine.scheduleDailyReminder(
                                        id != null ? id.intValue() : 2001,
                                        hour != null ? hour.intValue() : 5,
                                        minute != null ? minute.intValue() : 0,
                                        title,
                                        body
                                ));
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
    protected void onDestroy() {
        activeCompassSink = null;
        if (nativeEngine != null) {
            nativeEngine.shutdown();
        }
        super.onDestroy();
    }
}
