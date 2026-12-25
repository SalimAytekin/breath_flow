# Evenly R8 kuralları.
#
# Kütüphaneler (AndroidX, Firebase, Play services, ML Kit, CameraX, Kotlin)
# kendi "consumer" ProGuard kurallarını AAR içinde getirir; burada geniş
# "-keep class paket.** { *; }" kuralları kod karartmayı kapatıyordu (Play:
# "Kod karartma %16"). Yalnızca gerçekten gerekenler tutulur.

# Flutter gömülü motoru ve eklenti kayıt sınıfları (Flutter Gradle eklentisi
# de kendi kurallarını ekler; bunlar ek güvence).
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.plugins.** { *; }

# Kendi native kodumuz: Flutter kanalları üzerinden çağrılır.
-keep class com.breathflow.app.** { *; }

# Gson + flutter_local_notifications: zamanlanmış bildirimler Gson ile
# saklanır; TypeToken jenerik imzaları korunmazsa hatırlatıcılar kurulamaz
# ("TypeToken must be created with a type argument").
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep class com.dexterous.** { *; }

# MediaPipe (geliştirici menüsündeki deneysel poz modeli): paket kendi kuralını
# getirmiyor; native kod Java sınıflarını ve protobuf alanlarını adıyla arar.
-keep class com.google.mediapipe.** { *; }
-keepclassmembers class * extends com.google.protobuf.GeneratedMessageLite { <fields>; }
-dontwarn com.google.mediapipe.**

# Play Core (Flutter deferred components referansları; kullanılmıyor).
-dontwarn com.google.android.play.core.**

# App Check: SafetyNet sağlayıcısı uygulamadan çıkarıldı (kullanılmıyor,
# Play Integrity kullanılıyor); eklentinin ona olan referansı için.
-dontwarn com.google.firebase.appcheck.safetynet.**
-dontwarn com.google.android.gms.safetynet.**

-dontwarn okio.**
-dontwarn okhttp3.**
