pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.0.1" apply false
    // START: FlutterFire Configuration
    // Sürümler flutterfire_cli'ın pinlediği 4.3.15'ten yükseltildi — o sürüm
    // 2023'ten kalma ve buradaki AGP 9.0.1 ile uyumlu değil.
    id("com.google.gms.google-services") version("4.5.0") apply false
    // Crashlytics: release'te Android/Kotlin tarafı R8 ile minify edildiği
    // için mapping dosyasını yükler; olmadan java stack trace'leri okunmaz.
    id("com.google.firebase.crashlytics") version("3.0.7") apply false
    // END: FlutterFire Configuration
    id("org.jetbrains.kotlin.android") version "2.3.20" apply false
}

include(":app")
