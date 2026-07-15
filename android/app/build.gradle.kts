import com.google.firebase.crashlytics.buildtools.gradle.CrashlyticsExtension

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.logiko.efes"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.logiko.efes"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")

            configure<CrashlyticsExtension> {
                // R8 mapping dosyasını Google'a YÜKLEME. Bu adım release
                // build'i ağa bağımlı kılıyor ve bu makinede zaten patlıyor
                // (firebasecrashlyticssymbols.googleapis.com IPv4 kaydı DNS'te
                // zaman aşımına uğruyor -> UnknownHostException).
                //
                // Kaybımız: release'te R8 ile minify edilen Android/Kotlin
                // tarafının stack trace'leri okunmaz kalır. Bu uygulamada o
                // yüzey çok ince (MainActivity + eklentiler). Asıl önemsediğimiz
                // Dart hataları bundan ETKİLENMEZ — onlar recordError ile Dart
                // stack trace'i olarak gider, R8'in haberi bile olmaz.
                //
                // İhtiyaç olursa tek yapılacak: burayı true çevirmek.
                mappingFileUploadEnabled = false
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    // Android 12+'nin uygulama ikonunu otomatik göstermesini engelleyip
    // splash'i tamamen bizim kontrolümüze almak için (bkz. MainActivity.kt +
    // values/styles.xml LaunchTheme).
    implementation("androidx.core:core-splashscreen:1.0.1")
}

flutter {
    source = "../.."
}
