package com.zetabox.constructionflutter

import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.app.NotificationManager
import android.app.NotificationChannel
import android.media.AudioAttributes
import android.net.Uri

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.zetabox.constructionflutter/notification"
    
    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Create notification channel for Android 8.0 and above
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            createNotificationChannel()
        }
        
        // Set up method channel for communication between Flutter and native code
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "createNotificationChannel" -> {
                    // This method can be called from Flutter to create a notification channel
                    val channelId = call.argument<String>("channelId")
                    val channelName = call.argument<String>("channelName")
                    val channelDescription = call.argument<String>("channelDescription")
                    val importance = call.argument<Int>("importance") ?: NotificationManager.IMPORTANCE_HIGH
                    
                    if (channelId != null && channelName != null && channelDescription != null) {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            createCustomNotificationChannel(channelId, channelName, channelDescription, importance)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    } else {
                        result.error("INVALID_ARGUMENTS", "Channel ID, name, or description is null", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
    
    // Create default notification channel
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channelId = "zetabox_channel"
            val channelName = "ZetaBox Notifications"
            val channelDescription = "Notifications from ZetaBox Construction"
            val importance = NotificationManager.IMPORTANCE_HIGH
            
            val channel = NotificationChannel(channelId, channelName, importance).apply {
                description = channelDescription
                enableLights(true)
                enableVibration(true)
            }
            
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }
    
    // Create custom notification channel with specified parameters
    private fun createCustomNotificationChannel(channelId: String, channelName: String, channelDescription: String, importance: Int) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(channelId, channelName, importance).apply {
                description = channelDescription
                enableLights(true)
                enableVibration(true)
            }
            
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }
}
