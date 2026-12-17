# Flutter embedding: the engine resolves these classes by name.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Google Sign-In and Firestore reach a few entry points reflectively.
# Everything else in Firebase and Play Services ships its own consumer
# rules, so keeping the whole package would defeat R8 shrinking.
-keep class com.google.android.gms.auth.** { *; }
-keep class com.google.firebase.auth.** { *; }
-keep class com.google.firebase.firestore.** { *; }
-dontwarn com.google.**
