package com.ryvn.vpn

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import androidx.core.app.NotificationCompat

class RyvnVpnService : VpnService() {

    companion object {
        private const val CHANNEL_ID = "ryvn_vpn_channel"
        private const val NOTIFICATION_ID = 1001
        const val ACTION_CONNECT = "com.ryvn.vpn.CONNECT"
        const val ACTION_DISCONNECT = "com.ryvn.vpn.DISCONNECT"
        const val EXTRA_CONFIG = "xray_config"
    }

    private var tunInterface: ParcelFileDescriptor? = null
    private var xrayBridge: XrayBridge? = null
    private var isRunning = false

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_CONNECT -> {
                val config = intent.getStringExtra(EXTRA_CONFIG)
                if (config != null) startVpn(config)
            }
            ACTION_DISCONNECT -> stopVpn()
        }
        return START_STICKY
    }

    private fun startVpn(configJson: String) {
        if (isRunning) return
        try {
            val builder = Builder()
                .setSession("RYVN")
                .setMtu(1500)
                .addAddress("10.0.0.2", 32)
                .addRoute("0.0.0.0", 0)
                .addDnsServer("1.1.1.1")
                .addDnsServer("8.8.8.8")

            try {
                builder.addDisallowedApplication(packageName)
            } catch (_: Exception) { }

            tunInterface = builder.establish()

            xrayBridge = XrayBridge().apply {
                start(configJson, tunInterface!!.fileDescriptor)
            }

            isRunning = true
            startForeground(NOTIFICATION_ID, buildNotification())
        } catch (e: Exception) {
            stopVpn()
        }
    }

    private fun stopVpn() {
        try {
            xrayBridge?.stop()
            xrayBridge = null
            tunInterface?.close()
            tunInterface = null
        } catch (_: Exception) { }
        isRunning = false
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    private fun buildNotification(): Notification {
        val stopIntent = PendingIntent.getService(
            this, 0,
            Intent(this, RyvnVpnService::class.java).setAction(ACTION_DISCONNECT),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("RYVN فعال است")
            .setContentText("اتصال امن شما برقرار است")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setOngoing(true)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, "قطع", stopIntent)
            .build()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "RYVN VPN",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "وضعیت اتصال VPN"
                setShowBadge(false)
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    override fun onRevoke() {
        stopVpn()
        super.onRevoke()
    }

    override fun onDestroy() {
        stopVpn()
        super.onDestroy()
    }
}
