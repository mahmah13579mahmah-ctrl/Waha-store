package com.natawarlajlak.waha_store

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.security.MessageDigest
import java.util.concurrent.Executors

/**
 * The store's bridge to Android: installed versions, the "install unknown apps"
 * permission, handing an APK to Android's installer, opening apps, SHA-256 checks.
 */
class MainActivity : FlutterActivity() {
    private val io = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "waha_store/native")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "deviceInfo" -> result.success(
                            mapOf(
                                "sdk" to Build.VERSION.SDK_INT,
                                "abis" to Build.SUPPORTED_ABIS.toList(),
                                "cacheDir" to cacheDir.absolutePath,
                                "filesDir" to filesDir.absolutePath,
                                "storeVersionCode" to versionCodeOf(packageName),
                            )
                        )
                        "installedVersion" -> result.success(versionCodeOf(call.argument<String>("package")!!))
                        "canInstall" -> result.success(
                            Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
                                packageManager.canRequestPackageInstalls()
                        )
                        "openInstallSettings" -> {
                            val i = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                                Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:$packageName"))
                            else Intent(Settings.ACTION_SECURITY_SETTINGS)
                            startActivity(i)
                            result.success(true)
                        }
                        "installApk" -> {
                            val file = File(call.argument<String>("path")!!)
                            val uri = FileProvider.getUriForFile(this, "$packageName.files", file)
                            val i = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(uri, "application/vnd.android.package-archive")
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(i)
                            result.success(true)
                        }
                        "share" -> {
                            val send = Intent(Intent.ACTION_SEND).apply {
                                type = "text/plain"
                                putExtra(Intent.EXTRA_TEXT, call.argument<String>("text"))
                            }
                            startActivity(Intent.createChooser(send, call.argument<String>("title")))
                            result.success(true)
                        }
                        "openApp" -> {
                            val launch = packageManager.getLaunchIntentForPackage(call.argument<String>("package")!!)
                            if (launch != null) startActivity(launch)
                            result.success(launch != null)
                        }
                        "sha256" -> {
                            val path = call.argument<String>("path")!!
                            io.execute {
                                val hex = try { sha256Of(File(path)) } catch (e: Exception) { null }
                                runOnUiThread { result.success(hex) }
                            }
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("native", e.message, null)
                }
            }
    }

    /** Installed version code of [pkg], or null if it isn't installed. */
    private fun versionCodeOf(pkg: String): Long? = try {
        val info = packageManager.getPackageInfo(pkg, 0)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) info.longVersionCode
        else @Suppress("DEPRECATION") info.versionCode.toLong()
    } catch (e: PackageManager.NameNotFoundException) {
        null
    }

    private fun sha256Of(f: File): String {
        val md = MessageDigest.getInstance("SHA-256")
        FileInputStream(f).use { s ->
            val buf = ByteArray(1 shl 16)
            while (true) {
                val n = s.read(buf)
                if (n < 0) break
                md.update(buf, 0, n)
            }
        }
        return md.digest().joinToString("") { "%02x".format(it) }
    }
}
