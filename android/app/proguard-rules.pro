# Qalbe Salim — Safe R8 / ProGuard Rules (Generates proguard.map for Play Console, 0 warnings)

# Keep Flutter engine & plugin classes
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**
-dontwarn io.flutter.plugin.**

# Keep Qalbe Salim native Android engine, MainActivity, Services & Receivers
-keep class org.nayagram.qalbesalim.** { *; }

# Keep AndroidX Media3 ExoPlayer & MediaSession classes (Universal Quran Audio)
-keep class androidx.media3.** { *; }
-keep class androidx.media.** { *; }
-keep class android.support.v4.media.** { *; }
-dontwarn androidx.media3.**
-dontwarn androidx.media.**

# Keep AndroidX Biometric, Fragment & Lifecycle classes used by local_auth
-keep class androidx.biometric.** { *; }
-keep class androidx.fragment.app.** { *; }
-keep class androidx.lifecycle.** { *; }

# Keep SharedPreferences / DataStore classes
-keep class androidx.datastore.** { *; }
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
-dontwarn org.codehaus.mojo.animal_sniffer.**

# Preserve source & line info for clean Play Console crash deobfuscation
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
