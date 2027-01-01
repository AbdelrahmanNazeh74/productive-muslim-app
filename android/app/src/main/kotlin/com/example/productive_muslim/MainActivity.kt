package com.example.productive_muslim

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {

    private var adhanPlayer: AdhanPlayer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        adhanPlayer = AdhanPlayer(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onStop() {
        adhanPlayer?.stop()
        super.onStop()
    }
}
