package com.mohannd.godotaibridge

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.os.Build
import android.os.IBinder
import android.util.Log
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

class TunnelService : Service() {
    companion object {
        const val ACTION_START = "com.mohannd.godotaibridge.START"
        const val ACTION_STOP = "com.mohannd.godotaibridge.STOP"
        const val ACTION_STATUS = "com.mohannd.godotaibridge.STATUS"
        const val EXTRA_MCP_PATH = "mcp_path"
        const val EXTRA_STATE = "state"
        const val EXTRA_PUBLIC_URL = "public_url"
        const val EXTRA_MESSAGE = "message"
        private const val CHANNEL = "godot_ai_bridge_tunnel"
        private const val TAG = "GodotAIBridge"
    }

    @Volatile private var process: Process? = null
    @Volatile private var publicUrl: String = ""
    @Volatile private var mcpPath: String = "/mcp"

    override fun onCreate() {
        super.onCreate()
        if (Build.VERSION.SDK_INT >= 26) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(CHANNEL, "Godot MCP Tunnel", NotificationManager.IMPORTANCE_LOW)
            )
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                stopTunnel()
                stopForeground(STOP_FOREGROUND_REMOVE)
                stopSelf()
            }
            ACTION_STATUS -> broadcastStatus("running", "Tunnel status", publicUrl)
            else -> {
                mcpPath = normalizeMcpPath(intent?.getStringExtra(EXTRA_MCP_PATH) ?: "/mcp")
                startTunnel()
            }
        }
        return START_NOT_STICKY
    }

    private fun normalizeMcpPath(input: String): String {
        val clean = input.trim().removePrefix("http://127.0.0.1:39050").removePrefix("https://127.0.0.1:39050")
        return if (clean.startsWith("/mcp/")) clean else "/mcp"
    }

    private fun startTunnel() {
        if (process?.isAlive == true) {
            broadcastStatus("running", "Tunnel already running", publicUrl)
            return
        }
        val notification = if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(this, CHANNEL)
                .setContentTitle("Godot AI Bridge")
                .setContentText("Starting temporary Cloudflare Tunnel…")
                .setSmallIcon(android.R.drawable.stat_sys_upload)
                .setOngoing(true).build()
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this).setContentTitle("Godot AI Bridge")
                .setContentText("Starting tunnel…")
                .setSmallIcon(android.R.drawable.stat_sys_upload).build()
        }
        startForeground(41, notification)
        Thread {
            try {
                val detectedPath = fetchMcpPath()
                if (detectedPath.isEmpty()) {
                    val message = "Godot MCP server not detected. Open a project and enable the Godot AI Bridge addon first."
                    broadcastStatus("error", message, "")
                    stopForeground(STOP_FOREGROUND_REMOVE)
                    stopSelf()
                    return@Thread
                }
                mcpPath = detectedPath
                val binary = filesDir.resolve("cloudflared")
                if (!binary.exists()) {
                    try {
                        assets.open("arm64-v8a/cloudflared").use { input ->
                            binary.outputStream().use { output -> input.copyTo(output) }
                        }
                    } catch (_: Exception) {
                        val message = "cloudflared Android ARM64 binary is not packaged. Tunnel cannot start yet."
                        Log.e(TAG, message)
                        broadcastStatus("error", message, "")
                        return@Thread
                    }
                }
                binary.setExecutable(true, true)
                val proc = ProcessBuilder(
                    binary.absolutePath, "tunnel", "--no-autoupdate", "--url", "http://127.0.0.1:39050"
                ).redirectErrorStream(true).start()
                process = proc
                proc.inputStream.bufferedReader().useLines { lines ->
                    lines.forEach { line ->
                        Log.i(TAG, line)
                        val match = Regex("https://[a-zA-Z0-9-]+\\.trycloudflare\\.com").find(line)
                        if (match != null) {
                            publicUrl = match.value.trimEnd('/') + mcpPath
                            getSystemService(NotificationManager::class.java).notify(41, connectedNotification())
                            broadcastStatus("connected", "Cloudflare Quick Tunnel connected", publicUrl)
                        }
                    }
                }
                broadcastStatus("stopped", "cloudflared process ended", "")
            } catch (e: Exception) {
                Log.e(TAG, "Tunnel failed", e)
                broadcastStatus("error", e.message ?: "Tunnel failed", "")
            }
        }.start()
    }

    private fun fetchMcpPath(): String {
        var connection: HttpURLConnection? = null
        return try {
            connection = (URL("http://127.0.0.1:39050/health").openConnection() as HttpURLConnection).apply {
                connectTimeout = 2500
                readTimeout = 2500
                requestMethod = "GET"
            }
            if (connection.responseCode != 200) return ""
            val body = connection.inputStream.bufferedReader().use { it.readText() }
            val session = JSONObject(body).optString("session", "")
            if (session.matches(Regex("[a-fA-F0-9]{32}"))) "/mcp/$session" else ""
        } catch (e: Exception) {
            Log.w(TAG, "Could not detect local Godot MCP server", e)
            ""
        } finally {
            connection?.disconnect()
        }
    }

    private fun connectedNotification(): Notification {
        if (Build.VERSION.SDK_INT >= 26) {
            return Notification.Builder(this, CHANNEL)
                .setContentTitle("Godot AI Bridge connected")
                .setContentText("Temporary MCP link is ready")
                .setSmallIcon(android.R.drawable.stat_sys_upload).setOngoing(true).build()
        }
        @Suppress("DEPRECATION")
        return Notification.Builder(this)
            .setContentTitle("Godot AI Bridge connected")
            .setContentText("Temporary MCP link is ready")
            .setSmallIcon(android.R.drawable.stat_sys_upload).build()
    }

    private fun broadcastStatus(state: String, message: String, url: String) {
        sendBroadcast(Intent(ACTION_STATUS).setPackage(packageName)
            .putExtra(EXTRA_STATE, state)
            .putExtra(EXTRA_MESSAGE, message)
            .putExtra(EXTRA_PUBLIC_URL, url))
    }

    private fun stopTunnel() {
        process?.destroy()
        process = null
        publicUrl = ""
        broadcastStatus("stopped", "Tunnel stopped", "")
    }

    override fun onDestroy() {
        stopTunnel()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
