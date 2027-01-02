package com.example.productive_muslim

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {

    private var adhanPlayer: AdhanPlayer? = null
    private var ownAdhan: OwnAdhan? = null
    private var compass: Compass? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        adhanPlayer = AdhanPlayer(applicationContext, messenger)
        ownAdhan = OwnAdhan(this, messenger)
        AlarmMark(applicationContext, messenger)
        compass = Compass(this, messenger)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (ownAdhan?.onActivityResult(requestCode, resultCode, data) != true) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

    override fun onStop() {
        adhanPlayer?.stop()
        super.onStop()
    }

    override fun onDestroy() {
        compass?.stop()
        super.onDestroy()
    }
}
