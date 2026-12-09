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

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        nativeEngine = new QalbeNativeEngine(this);

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), METHOD_CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    try {
                        if (nativeEngine == null) {
                            result.success(false);
                            return;
                        }
                        switch (call.method) {
                            case "vibratePattern": {
                                String pattern = call.argument("pattern");
                                result.success(nativeEngine.triggerHapticPattern(pattern));
                                break;
                            }
                            case "setScreenSecure": {
                                Boolean enabled = call.argument("enabled");
                                result.success(nativeEngine.setScreenSecure(Boolean.TRUE.equals(enabled)));
                                break;
                            }
                            case "getQiblaBearing": {
                                Object latObj = call.argument("lat");
                                Object lonObj = call.argument("lon");
                                double safeLat = (latObj instanceof Number) ? ((Number) latObj).doubleValue() : 23.8103;
                                double safeLon = (lonObj instanceof Number) ? ((Number) lonObj).doubleValue() : 90.4125;
                                result.success(nativeEngine.calculateQiblaBearing(safeLat, safeLon));
                                break;
                            }
                            case "showLocalNotification": {
                                String title = call.argument("title");
                                String body = call.argument("body");
                                result.success(nativeEngine.showLocalNotification(title, body));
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
                        if (nativeEngine != null) {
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
        activeCompassSink = null;
        if (nativeEngine != null) {
            nativeEngine.stopCompass();
        }
    }
}
