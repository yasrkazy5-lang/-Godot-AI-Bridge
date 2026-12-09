package com.mohannd.godotaibridge

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Bundle
import android.os.Build
import android.content.pm.PackageManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

class MainActivity : Activity() {
    private lateinit var status: TextView
    private lateinit var url: TextView

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action != TunnelService.ACTION_STATUS) return
            status.text = "${intent.getStringExtra(TunnelService.EXTRA_STATE)}: ${intent.getStringExtra(TunnelService.EXTRA_MESSAGE)}"
            url.text = intent.getStringExtra(TunnelService.EXTRA_PUBLIC_URL).orEmpty()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 41)
        }
        status = TextView(this).apply { text = "Ready. Open Godot and enable the addon."; textSize = 16f }
        url = TextView(this).apply { text = "Public MCP URL will appear here"; textSize = 14f; setTextIsSelectable(true) }

        val start = Button(this).apply {
            text = "Start MCP Tunnel"
            setOnClickListener {
                val intent = Intent(this@MainActivity, TunnelService::class.java)
                    .setAction(TunnelService.ACTION_START)
                startForegroundService(intent)
                status.text = "Starting temporary tunnel…"
            }
        }
        val copy = Button(this).apply {
            text = "Copy MCP URL"
            setOnClickListener {
                val value = url.text.toString()
                if (value.startsWith("https://")) {
                    val clipboard = getSystemService(CLIPBOARD_SERVICE) as ClipboardManager
                    clipboard.setPrimaryClip(ClipData.newPlainText("Godot MCP URL", value))
                    status.text = "MCP URL copied"
                } else status.text = "No public URL yet"
            }
        }
        val stop = Button(this).apply {
            text = "Stop Tunnel"
            setOnClickListener { startService(Intent(this@MainActivity, TunnelService::class.java).setAction(TunnelService.ACTION_STOP)) }
        }
        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(24, 32, 24, 32)
            addView(TextView(this@MainActivity).apply { text = "Godot AI Bridge Companion"; textSize = 22f })
            addView(TextView(this@MainActivity).apply { text = "Open your Godot project and enable the addon. Then tap Start; the companion discovers the current session path automatically." })
            addView(start)
            addView(status)
            addView(url)
            addView(copy)
            addView(stop)
        }
        setContentView(layout)
    }

    @Suppress("DEPRECATION")
    override fun onStart() {
        super.onStart()
        val filter = IntentFilter(TunnelService.ACTION_STATUS)
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(receiver, filter, RECEIVER_NOT_EXPORTED)
        else registerReceiver(receiver, filter)
    }

    override fun onStop() {
        unregisterReceiver(receiver)
        super.onStop()
    }
}
