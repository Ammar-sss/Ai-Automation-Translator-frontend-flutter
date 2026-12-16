# Flutter Engine & Plugin Keep Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }

# Preserve Native and Synthetic Entry points
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod

# Keep Flutter Generated Plugin Registrant
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# Google Play Core & Split Install (referenced by Flutter embedding dynamic delivery)
-keep class com.google.android.play.core.splitinstall.** { *; }
-keep class com.google.android.play.core.tasks.** { *; }
-dontwarn com.google.android.play.core.**

# Retrofit, OkHttp, and Networking
-keepattributes Signature
-keepattributes *Annotation*
-keep class retrofit2.** { *; }
-keep class okhttp3.** { *; }
-dontwarn retrofit2.**
-dontwarn okhttp3.**

# Sentry Error Reporting
-dontwarn io.sentry.**
-keep class io.sentry.** { *; }

# Drift & SQLite
-dontwarn sqlite3.**
-dontwarn drift.**
