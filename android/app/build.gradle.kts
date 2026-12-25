import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Load keystore properties
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.breathflow.app"
    compileSdk = 36
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { rootProject.file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.breatheflow.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://docs.flutter.dev/deployment/android#reviewing-the-build-configuration.
        // Android 7.0+. Alt sınırı flutter_tts (sesli koçluk) belirliyor; yayındaki 1.1.1 23'tü.
        minSdkVersion(24)
        // Google Play (31 Ağu 2026+): güncelleme için Android 16 / API 36 hedefi zorunlu.
        // Flutter 3.29.2 varsayılanı hâlâ 35; bu yüzden açıkça 36 set edilir.
        targetSdk = 36
        versionCode = flutter.versionCode.toInt()
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Use release signing config
            signingConfig = signingConfigs.getByName("release")

            // Enable code shrinking and resource shrinking for smaller APKs
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                file("proguard-rules.pro")
            )
            
            // 🚨 Crashlytics Symbol Mapping Configuration
            // Bu ayar obfuscation sonrası stack trace'leri demangle edebilmek için gerekli
            ndk {
                debugSymbolLevel = "SYMBOL_TABLE"
            }
        }
        
        debug {
            // Debug build için de symbol mapping aktif
            ndk {
                debugSymbolLevel = "SYMBOL_TABLE"
            }
        }
    }

    buildFeatures {
        buildConfig = true
    }

}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")

    // MLKit Pose Detection
    implementation("com.google.mlkit:pose-detection:18.0.0-beta5")
    implementation("com.google.mlkit:pose-detection-accurate:18.0.0-beta5")
    implementation("com.google.mlkit:camera:16.0.0-beta3")
    // MediaPipe Pose Landmarker: deneysel, geliştirici menüsünden seçilir (iOS ile aynı sürüm).
    implementation("com.google.mediapipe:tasks-vision:0.10.35")

    // CameraX (1.4.0+ gerekli: 16 KB sayfa boyutu uyumu)
    implementation("androidx.camera:camera-camera2:1.4.2")
    implementation("androidx.camera:camera-lifecycle:1.4.2")
    implementation("androidx.camera:camera-view:1.4.2")

    // Supporting libraries
    implementation("com.google.code.gson:gson:2.8.6")
    implementation("com.google.guava:guava:27.1-android")
    implementation("com.google.android.odml:image:1.0.0-beta1")
    implementation("androidx.appcompat:appcompat:1.2.0")
    implementation("androidx.constraintlayout:constraintlayout:2.0.4")
    implementation("androidx.multidex:multidex:2.0.1")

    configurations.all {
        exclude(group = "com.google.guava", module = "listenablefuture")
        // SafetyNet kullanımdan kalktı (Play uyarısı). firebase_app_check
        // eklentisi onu getiriyor ama uygulama yalnız Play Integrity kullanır
        // (bkz. lib/services/app_check_setup.dart).
        exclude(group = "com.google.firebase", module = "firebase-appcheck-safetynet")
        exclude(group = "com.google.android.gms", module = "play-services-safetynet")
    }
}
