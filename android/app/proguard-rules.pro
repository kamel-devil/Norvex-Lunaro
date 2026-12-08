# Flutter Core Keep Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.provider.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# Preserve JNI/Native methods for Flutter engine and C/C++ libraries
-keepclasseswithmembers class * {
    native <methods>;
}

# Preserve Enum values
-keepclassmembers class * extends java.lang.Enum {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Keep attributes required for reflection, serialization, and annotations
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod,SourceFile,LineNumberTable

# AndroidX WorkManager & Startup (CRITICAL: prevents crash on app launch via InitializationProvider)
-keep class androidx.work.** { *; }
-keep class androidx.work.impl.** { *; }
-keep class androidx.work.impl.WorkDatabase** { *; }
-keep class androidx.startup.** { *; }
-dontwarn androidx.work.**

# AndroidX Room & SQLite (Used by WorkManager WorkDatabase and local DB)
-keep class * extends androidx.room.RoomDatabase { *; }
-keep class androidx.room.** { *; }
-dontwarn androidx.room.**

# Flutter Plugins Keep Rules (Prevents reflection crashes in Release mode)
-keep class vn.hunghd.flutterdownloader.** { *; }
-keep class com.pichillilorenzo.flutter_inappwebview_android.** { *; }
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.baseflow.** { *; }
-keep class io.flutter.plugins.** { *; }

# Suppress missing class warnings for Play Core deferred components & optional APIs
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**

# Firebase
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Google Play Services & Google Maps
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Networking & JSON serialization (Dio, Http, Gson, OkHttp)
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
-dontwarn okio.**
-dontwarn javax.annotation.**

# Drift Database / SQLite
-dontwarn com.sqlite.job.**

# Suppress harmless warnings from Flutter plugins
-dontwarn io.flutter.embedding.handshake.**
