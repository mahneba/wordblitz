# Flutter wrapper
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Kotlin stdlib
-dontwarn kotlin.**
-keep class kotlin.** { *; }

# Drift / SQLite — keep generated table/DAO classes
-keep class com.wordblitz.** { *; }

# WorkManager
-keep class androidx.work.** { *; }

# Home Widget
-keep class es.antonborri.home_widget.** { *; }

# Syncfusion PDF
-keep class com.syncfusion.** { *; }

# Google Play Core (referenced by Flutter engine; not used at runtime for sideloaded APKs)
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# Prevent stripping of classes used via reflection (drift codegen)
-keepattributes *Annotation*
-keepattributes Signature
