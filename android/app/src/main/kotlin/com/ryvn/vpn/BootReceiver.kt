package com.ryvn.vpn

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/// راه‌اندازی خودکار VPN در بوت دستگاه
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            val prefs = context.getSharedPreferences("ryvn_prefs", Context.MODE_PRIVATE)
            val auto = prefs.getBoolean("ryvn_auto_connect", false)
            if (auto) {
                val i = Intent(context, RyvnVpnService::class.java).apply {
                    action = RyvnVpnService.ACTION_CONNECT
                }
                context.startService(i)
            }
        }
    }
}
