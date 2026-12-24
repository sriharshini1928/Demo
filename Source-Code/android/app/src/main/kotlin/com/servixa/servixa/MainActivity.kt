package com.servixa.servixa

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.servixa/storage"
    private val prefsName = "servixa_local_storage"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = applicationContext.getSharedPreferences(prefsName, Context.MODE_PRIVATE)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "read" -> {
                        val key = call.argument<String>("key")
                        if (key == null) {
                            result.error("INVALID_ARG", "Missing storage key", null)
                        } else {
                            result.success(prefs.getString(key, null))
                        }
                    }

                    "write" -> {
                        val key = call.argument<String>("key")
                        val value = call.argument<String>("value")
                        if (key == null || value == null) {
                            result.error("INVALID_ARG", "Missing storage key or value", null)
                        } else {
                            prefs.edit().putString(key, value).apply()
                            result.success(null)
                        }
                    }

                    "remove" -> {
                        val key = call.argument<String>("key")
                        if (key == null) {
                            result.error("INVALID_ARG", "Missing storage key", null)
                        } else {
                            prefs.edit().remove(key).apply()
                            result.success(null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
