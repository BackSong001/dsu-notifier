package com.dsu.notifier

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import java.util.UUID
import java.security.SecureRandom
import android.util.Base64
import com.google.android.play.core.appupdate.AppUpdateManager
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.appupdate.AppUpdateOptions
import com.google.android.play.core.install.InstallStateUpdatedListener
import com.google.android.play.core.install.model.AppUpdateType
import com.google.android.play.core.install.model.InstallStatus
import com.google.android.play.core.install.model.UpdateAvailability
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "dsu_notifier/native"
    private val notificationChannel = "new_notices"
    private val permissionRequest = 1001
    private val appUpdateRequest = 1002
    private var nativeChannel: MethodChannel? = null
    private var pendingNoticeUrl: String? = null
    private lateinit var appUpdateManager: AppUpdateManager
    private var updateListenerRegistered = false
    private val installStateListener = InstallStateUpdatedListener { state ->
        if (state.installStatus() == InstallStatus.DOWNLOADED) {
            nativeChannel?.invokeMethod("appUpdateDownloaded", null)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        appUpdateManager = AppUpdateManagerFactory.create(this)
        pendingNoticeUrl = extractSafeNoticeUrl(intent)
    }

    override fun onResume() {
        super.onResume()
        appUpdateManager.appUpdateInfo.addOnSuccessListener { info ->
            if (info.installStatus() == InstallStatus.DOWNLOADED) {
                nativeChannel?.invokeMethod("appUpdateDownloaded", null)
            }
        }
    }

    override fun onDestroy() {
        if (updateListenerRegistered) {
            appUpdateManager.unregisterListener(installStateListener)
            updateListenerRegistered = false
        }
        super.onDestroy()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val url = extractSafeNoticeUrl(intent) ?: return
        val channel = nativeChannel
        if (channel != null) {
            channel.invokeMethod("openNoticeTab", mapOf("url" to url))
        } else {
            pendingNoticeUrl = url
        }
    }

    private fun extractSafeNoticeUrl(intent: Intent?): String? =
        safeNoticeUri(intent?.getStringExtra("notice_url"))?.toString()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        createNotificationChannel()
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        nativeChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "deviceIdentity" -> {
                    val preferences = getSharedPreferences("device_identity", MODE_PRIVATE)
                    val id = preferences.getString("id", null) ?: UUID.randomUUID().toString()
                    val secret = preferences.getString("secret", null) ?: ByteArray(32).also { SecureRandom().nextBytes(it) }.let { Base64.encodeToString(it, Base64.NO_WRAP or Base64.URL_SAFE) }
                    preferences.edit().putString("id", id).putString("secret", secret).commit()
                    result.success(mapOf("id" to id, "secret" to secret))
                }
                "readCache" -> {
                    val key = call.argument<String>("key")
                    if (key.isNullOrEmpty()) {
                        result.success(null)
                    } else {
                        val prefs = getSharedPreferences("dsu_local_cache", MODE_PRIVATE)
                        result.success(prefs.getString(key, null))
                    }
                }
                "writeCache" -> {
                    val key = call.argument<String>("key")
                    val value = call.argument<String>("value")
                    if (!key.isNullOrEmpty()) {
                        val prefs = getSharedPreferences("dsu_local_cache", MODE_PRIVATE)
                        prefs.edit().apply {
                            if (value == null) remove(key) else putString(key, value)
                            apply()
                        }
                    }
                    result.success(null)
                }
                "consumeInitialNoticeUrl" -> {
                    val url = pendingNoticeUrl
                    pendingNoticeUrl = null
                    result.success(url)
                }
                "checkForAppUpdate" -> {
                    checkForFlexibleUpdate()
                    result.success(null)
                }
                "completeAppUpdate" -> {
                    appUpdateManager.completeUpdate()
                    result.success(null)
                }
                "openNotificationSettings" -> {
                    val settingsIntent = if (Build.VERSION.SDK_INT >= 26) {
                        Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    } else {
                        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
                    }
                    try {
                        startActivity(settingsIntent)
                        result.success(null)
                    } catch (_: android.content.ActivityNotFoundException) {
                        result.error("SETTINGS_UNAVAILABLE", "Notification settings are unavailable", null)
                    }
                }
                "requestNotifications" -> result.success(requestNotifications())
                "showTestNotification" -> { showTestNotification(); result.success(null) }
                "showNotification" -> {
                    showNotification(
                        call.argument<String>("title") ?: "새 공지 알림",
                        call.argument<String>("body") ?: "새 공지사항이 등록되었습니다.",
                        call.argument<String>("url"),
                    )
                    result.success(null)
                }
                "openUrl" -> {
                    val uri = safeExternalUri(call.argument<String>("url"))
                    if (uri == null) result.error("INVALID_URL", "Invalid notice URL", null)
                    else try {
                        startActivity(Intent(Intent.ACTION_VIEW, uri))
                        result.success(null)
                    } catch (_: android.content.ActivityNotFoundException) {
                        result.error("NO_BROWSER", "No browser available", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun checkForFlexibleUpdate() {
        appUpdateManager.appUpdateInfo.addOnSuccessListener { info ->
            if (info.installStatus() == InstallStatus.DOWNLOADED) {
                nativeChannel?.invokeMethod("appUpdateDownloaded", null)
                return@addOnSuccessListener
            }
            if (info.updateAvailability() == UpdateAvailability.UPDATE_AVAILABLE &&
                info.isUpdateTypeAllowed(AppUpdateType.FLEXIBLE)
            ) {
                if (!updateListenerRegistered) {
                    appUpdateManager.registerListener(installStateListener)
                    updateListenerRegistered = true
                }
                try {
                    appUpdateManager.startUpdateFlowForResult(
                        info,
                        this,
                        AppUpdateOptions.newBuilder(AppUpdateType.FLEXIBLE).build(),
                        appUpdateRequest,
                    )
                } catch (_: Exception) {
                    // 사이드로드/미지원 환경에서는 앱 사용을 방해하지 않는다.
                }
            }
        }
    }

    private fun safeNoticeUri(url: String?): Uri? {
        val uri = url?.let { Uri.parse(it) } ?: return null
        return uri.takeIf { it.scheme == "https" && it.host == "www.dongseo.ac.kr" && it.userInfo == null && (it.port == -1 || it.port == 443) }
    }

    private fun safeExternalUri(url: String?): Uri? {
        val uri = url?.let { Uri.parse(it) } ?: return null
        return uri.takeIf {
            it.userInfo == null &&
                ((it.host == "www.dongseo.ac.kr" && it.scheme == "https" &&
                    (it.port == -1 || it.port == 443)) ||
                    (it.host == "www.lunchmenu.co.kr" && it.scheme == "http" &&
                        it.path == "/menu/latest" && (it.port == -1 || it.port == 80)))
        }
    }

    private fun requestNotifications(): Boolean {
        if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), permissionRequest)
            return false
        }
        return true
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= 26) {
            val channel = NotificationChannel(notificationChannel, "새 공지", NotificationManager.IMPORTANCE_DEFAULT)
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
    }

    private fun showTestNotification() {
        showNotification("새 공지 알림", "테스트 공지사항이 등록되었습니다.", null)
    }

    private fun showNotification(title: String, body: String, url: String?) {
        if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return
        val safeUri = safeNoticeUri(url)
        val intent = if (safeUri != null) {
            // URL이 있으면 앱으로 열어서 딥링크 처리
            Intent(this, MainActivity::class.java).apply {
                putExtra("notice_url", safeUri.toString())
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
        } else {
            Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
        }
        // 알림마다 다른 ID를 사용해 여러 공지를 동시에 표시한다.
        val notificationId = System.nanoTime().toInt()
        val pendingIntent = PendingIntent.getActivity(
            this,
            notificationId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            android.app.Notification.Builder(this, notificationChannel)
        } else {
            android.app.Notification.Builder(this)
        }
        val notification = builder
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(android.app.Notification.PRIORITY_DEFAULT)
            .setContentIntent(pendingIntent)
            .setAutoCancel(true)
            .build()
        getSystemService(NotificationManager::class.java).notify(notificationId, notification)
    }
}
