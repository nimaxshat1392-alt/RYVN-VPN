package com.ryvn.vpn

import android.content.Intent
import android.net.VpnService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "com.ryvn.vpn/native"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "prepareVpn" -> {
                        val intent = VpnService.prepare(this)
                        if (intent != null) {
                            startActivityForResult(intent, 1001)
                            result.success(false)
                        } else {
                            result.success(true)
                        }
                    }
                    "startVpn" -> {
                        val config = call.argument<String>("config")
                        if (config != null) {
                            val intent = Intent(this, RyvnVpnService::class.java).apply {
                                action = RyvnVpnService.ACTION_CONNECT
                                putExtra(RyvnVpnService.EXTRA_CONFIG, config)
                            }
                            startService(intent)
                            result.success(true)
                        } else {
                            result.error("INVALID_CONFIG", "Config is null", null)
                        }
                    }
                    "stopVpn" -> {
                        val intent = Intent(this, RyvnVpnService::class.java).apply {
                            action = RyvnVpnService.ACTION_DISCONNECT
                        }
                        startService(intent)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
