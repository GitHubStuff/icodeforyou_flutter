// /Users/denm4/AppDevelopment/icodeforyou_flutter/programs/test_app/android/app/src/main/kotlin/com/icodeforyou/test_app/MainActivity.kt
package com.icodeforyou.test_app

import android.os.Bundle
import android.view.WindowInsets
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Keep the status bar hidden until Dart takes control of it.
        window.insetsController?.hide(WindowInsets.Type.statusBars())
    }
}
