// ✅ CRITICAL: Required imports for signing configuration
import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    // Firebase Google Services (google-services.json 연동)
    // id("com.google.gms.google-services")  // ← Firebase 추가 시 주석 해제
}

android {
    namespace = "com.necutcash.snap"
    compileSdk = 36
    ndkVersion = "27.0.12077973"

    compileOptions {
        // Java 8+ API 지원 (Firebase, AdMob 요구사항)
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.necutcash.snap"
        // Android 6.0 이상 타겟 (카메라 런타임 권한 지원)
        minSdk = flutter.minSdkVersion
        targetSdk = 35
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // 멀티덱스 활성화 (Firebase + AdMob 메서드 수 초과 대비)
        multiDexEnabled = true

        // 카카오 SDK 네이티브 키 (BuildConfig 접근용)
        buildConfigField("String", "KAKAO_NATIVE_APP_KEY", "\"YOUR_KAKAO_NATIVE_APP_KEY\"")
    }

    signingConfigs {
        create("release") {
            // 배포 시 key.properties 파일에서 읽어오도록 설정
            // storeFile = file(System.getenv("KEYSTORE_PATH") ?: "release.jks")
            // storePassword = System.getenv("KEYSTORE_PASSWORD") ?: ""
            // keyAlias = System.getenv("KEY_ALIAS") ?: ""
            // keyPassword = System.getenv("KEY_PASSWORD") ?: ""
        }
    }

    buildTypes {
        debug {
            isDebuggable = true
            applicationIdSuffix = ".debug"
            versionNameSuffix = "-DEBUG"
        }
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            // TODO: 실제 릴리즈 서명 설정 시 아래 주석 해제
            // signingConfig = signingConfigs.getByName("release")
            signingConfig = signingConfigs.getByName("debug") // 임시
        }
    }

    buildFeatures {
        buildConfig = true
    }

    // APK 분할 (아키텍처별 빌드 - 용량 최적화)
    splits {
        abi {
            isEnable = true
            reset()
            include("arm64-v8a", "armeabi-v7a", "x86_64")
            isUniversalApk = true
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Java 8+ API 역호환 (coreLibraryDesugaring)
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")

    // 멀티덱스
    implementation("androidx.multidex:multidex:2.0.1")

    // Firebase BoM (BOM으로 버전 일괄 관리) - Firebase 추가 시 주석 해제
    // implementation(platform("com.google.firebase:firebase-bom:33.4.0"))
    // implementation("com.google.firebase:firebase-analytics-ktx")
    // implementation("com.google.firebase:firebase-auth-ktx")
    // implementation("com.google.firebase:firebase-firestore-ktx")
    // implementation("com.google.firebase:firebase-storage-ktx")

    // 카카오 로그인 SDK
    // implementation("com.kakao.sdk:v2-user:2.20.0")

    // Google AdMob
    // implementation("com.google.android.gms:play-services-ads:23.3.0")
}

