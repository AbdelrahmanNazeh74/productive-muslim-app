# flutter_local_notifications stores scheduled notifications as JSON with Gson,
# which reads generic types at run time.
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.dexterous.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken

# Named in strings by the home_widget plugin.
-keep class com.example.productive_muslim.ProductiveMuslimWidgetProvider { *; }

# Isar calls back into these from native code.
-keep class dev.isar.** { *; }
