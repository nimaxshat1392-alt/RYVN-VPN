package com.ryvn.vpn

class XrayBridge {

    private var isRunning = false

    fun start(configJson: String, tunFd: Int) {
        if (isRunning) return
        // در پیاده‌سازی واقعی: XrayCore.start(configJson, tunFd)
        isRunning = true
    }

    fun stop() {
        if (!isRunning) return
        // XrayCore.stop()
        isRunning = false
    }

    fun isActive(): Boolean = isRunning
}
