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

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        nativeEngine = new QalbeNativeEngine(this);

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), METHOD_CHANNEL)
                .setMethodCallHandler((call, result) -> {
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
                            Double lat = call.argument("lat");
                            Double lon = call.argument("lon");
                            double safeLat = lat != null ? lat : 23.8103;
                            double safeLon = lon != null ? lon : 90.4125;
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
                });

        new EventChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), COMPASS_CHANNEL)
                .setStreamHandler(new EventChannel.StreamHandler() {
                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        nativeEngine.startCompass(degrees -> runOnUiThread(() -> {
                            try {
                                events.success(degrees);
                            } catch (Exception ignored) {
                            }
                        }));
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        nativeEngine.stopCompass();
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
}
