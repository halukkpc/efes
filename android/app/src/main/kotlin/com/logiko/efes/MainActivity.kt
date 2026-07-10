package com.logiko.efes

import android.os.Bundle
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // super.onCreate() ÖNCESİ çağrılmalı (AndroidX SplashScreen API şartı).
        // LaunchTheme'i (values/styles.xml) devralır; ikon şeffaf olduğundan
        // (transparent_icon.xml) görünür bir ikon flaşı olmaz.
        installSplashScreen()
        super.onCreate(savedInstanceState)
    }
}
