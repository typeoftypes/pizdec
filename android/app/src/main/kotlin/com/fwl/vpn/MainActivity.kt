package com.fwl.vpn

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.fwl.vpn/xray"
    private val EVENTS = "com.fwl.vpn/xray_events"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "initialize" -> {
                        // TODO: load Xray native library
                        result.success(true)
                    }
                    "start" -> {
                        val config = call.argument<String>("config")
                        // TODO: start VpnService with Xray config
                        // FwlVpnService.start(this, config)
                        result.success(true)
                    }
                    "stop" -> {
                        // TODO: stop VpnService
                        result.success(true)
                    }
                    "measureDelay" -> {
                        result.success("42")
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENTS)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    // TODO: push status & traffic stats
                }
                override fun onCancel(arguments: Any?) {}
            })
    }
}
