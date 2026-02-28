# 네컷캐시 ProGuard 규칙

# Flutter 보존
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Firebase 보존
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# Kotlin Coroutines
-keepnames class kotlinx.coroutines.internal.MainDispatcherFactory {}
-keepnames class kotlinx.coroutines.CoroutineExceptionHandler {}

# AdMob
-keep class com.google.android.gms.ads.** { *; }
-keep public class com.google.android.gms.ads.MobileAds { *; }

# 카카오 SDK
-keep class com.kakao.** { *; }
-keepattributes *Annotation*

# 모델 클래스 보존 (Firestore 직렬화)
-keep class com.necutcash.app.data.** { *; }

# JSON 파싱 보존
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# 스택 트레이스 가독성 유지
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Flutter Play Store Split Application
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# Google Mobile Ads
-keep class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.gms.**

# Kotlin
-dontwarn kotlin.**
-keep class kotlin.** { *; }
