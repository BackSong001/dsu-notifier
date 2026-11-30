package com.dsu.notifier

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.pm.PackageManager
import android.content.Intent
import android.os.Build
import io.flutter.plugins.firebase.messaging.FlutterFirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage

class GroupedFirebaseMessagingService : FlutterFirebaseMessagingService() {
    override fun onMessageReceived(message: RemoteMessage) {
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) return
        val payload = message.data
        val title = payload["title"] ?: message.notification?.title ?: "새 공지 알림"
        val body = payload["body"] ?: message.notification?.body ?: "새 공지사항이 등록되었습니다."
        val noticeId = payload["notice_id"] ?: message.messageId ?: System.nanoTime().toString()
        val notificationId = noticeId.hashCode().let { if (it == SUMMARY_ID) it + 1 else it }
        val manager = getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "새 공지", NotificationManager.IMPORTANCE_DEFAULT),
            )
        }

        val intent = Intent(this, MainActivity::class.java).apply {
            payload["url"]?.let { putExtra("notice_url", it) }
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val child = notificationBuilder()
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(body)
            .setContentIntent(PendingIntent.getActivity(this, notificationId, intent, pendingFlags()))
            .setAutoCancel(true)
            .setGroup(GROUP_KEY)
            .build()
        manager.notify(notificationId, child)

        val count = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            manager.activeNotifications.count { it.notification.group == GROUP_KEY && it.id != SUMMARY_ID }
        } else 1
        val summaryIntent = PendingIntent.getActivity(
            this, SUMMARY_ID, Intent(this, MainActivity::class.java), pendingFlags(),
        )
        val summary = notificationBuilder()
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle("새 공지 ${count}건")
            .setContentText("새 공지사항이 등록되었습니다.")
            .setContentIntent(summaryIntent)
            .setGroup(GROUP_KEY)
            .setGroupSummary(true)
            .setGroupAlertBehavior(Notification.GROUP_ALERT_CHILDREN)
            .setOnlyAlertOnce(true)
            .setNumber(count)
            .build()
        manager.notify(SUMMARY_ID, summary)
    }

    private fun notificationBuilder() = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        Notification.Builder(this, CHANNEL_ID)
    } else Notification.Builder(this)

    private fun pendingFlags() = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE

    companion object {
        private const val CHANNEL_ID = "new_notices"
        private const val GROUP_KEY = "com.dsu.notifier.NEW_NOTICES"
        private const val SUMMARY_ID = 73001
    }
}
