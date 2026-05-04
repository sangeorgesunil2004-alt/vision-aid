//package com.example.vlm;
//
//import android.content.BroadcastReceiver;
//import android.content.Context;
//import android.content.Intent;
//import android.content.IntentFilter;
//import android.provider.Telephony;
//import android.telephony.SmsMessage;
//import android.util.Log;
//
//import androidx.annotation.NonNull;
//
//import java.util.HashMap;
//import java.util.Map;
//
//import io.flutter.embedding.android.FlutterActivity;
//import io.flutter.embedding.engine.FlutterEngine;
//import io.flutter.plugin.common.EventChannel;
//import io.flutter.plugin.common.MethodChannel;
//
//public class MainActivity extends FlutterActivity {
//
//    private static final String CHANNEL = "com.example.sms_notification_reader/channel";
//    private static final String EVENTS = "com.example.sms_notification_reader/events";
//
//    private EventChannel.EventSink eventSink;
//    private BroadcastReceiver smsReceiver;
//
//    @Override
//    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
//        super.configureFlutterEngine(flutterEngine);
//
//        // Method channel
//        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
//                .setMethodCallHandler((call, result) -> {
//                    if (call.method.equals("startSmsListener")) {
//                        startSmsReceiver();
//                        result.success(null);
//                    } else if (call.method.equals("stopSmsListener")) {
//                        stopSmsReceiver();
//                        result.success(null);
//                    } else {
//                        result.notImplemented();
//                    }
//                });
//
//        // Event channel
//        new EventChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), EVENTS)
//                .setStreamHandler(new EventChannel.StreamHandler() {
//                    @Override
//                    public void onListen(Object arguments, EventChannel.EventSink events) {
//                        eventSink = events;
//                        Log.d("FlutterSMS", "EventChannel connected.");
//                    }
//
//                    @Override
//                    public void onCancel(Object arguments) {
//                        eventSink = null;
//                        Log.d("FlutterSMS", "EventChannel disconnected.");
//                    }
//                });
//    }
//
//    private void startSmsReceiver() {
//        if (smsReceiver != null) return;
//
//        smsReceiver = new BroadcastReceiver() {
//            @Override
//            public void onReceive(Context context, Intent intent) {
//                if (Telephony.Sms.Intents.SMS_RECEIVED_ACTION.equals(intent.getAction())) {
//                    for (SmsMessage smsMessage : Telephony.Sms.Intents.getMessagesFromIntent(intent)) {
//                        String sender = smsMessage.getOriginatingAddress();
//                        String body = smsMessage.getMessageBody();
//
//                        Log.d("SmsReceiver", "SMS received from: " + sender);
//                        Log.d("SmsReceiver", "SMS body: " + body);
//
//                        if (eventSink != null) {
//                            Map<String, Object> message = new HashMap<>();
//                            message.put("address", sender);
//                            message.put("body", body);
//                            eventSink.success(message);
//                        }
//                    }
//                }
//            }
//        };
//
//        IntentFilter filter = new IntentFilter(Telephony.Sms.Intents.SMS_RECEIVED_ACTION);
//        registerReceiver(smsReceiver, filter);
//        Log.d("FlutterSMS", "SMS receiver registered.");
//    }
//
//    private void stopSmsReceiver() {
//        if (smsReceiver != null) {
//            unregisterReceiver(smsReceiver);
//            smsReceiver = null;
//            Log.d("FlutterSMS", "SMS receiver unregistered.");
//        }
//    }
//}

package com.example.vlm;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.media.AudioManager;
import android.os.Bundle;
import android.provider.Telephony;
import android.telephony.SmsMessage;
import android.util.Log;

import androidx.annotation.NonNull;

import java.util.HashMap;
import java.util.Map;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {

    // SMS channels
    private static final String SMS_CHANNEL = "com.example.sms_notification_reader/channel";
    private static final String SMS_EVENTS = "com.example.sms_notification_reader/events";

    // Volume channel
    private static final String VOLUME_CHANNEL = "com.example.volumeWatcher";

    private EventChannel.EventSink eventSink;
    private BroadcastReceiver smsReceiver;
    private AudioManager audioManager;
    private BroadcastReceiver volumeReceiver;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        // Initialize AudioManager for volume monitoring
        audioManager = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
        setupVolumeReceiver();
    }

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        // SMS Method channel
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), SMS_CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    if (call.method.equals("startSmsListener")) {
                        startSmsReceiver();
                        result.success(null);
                    } else if (call.method.equals("stopSmsListener")) {
                        stopSmsReceiver();
                        result.success(null);
                    } else {
                        result.notImplemented();
                    }
                });

        // SMS Event channel
        new EventChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), SMS_EVENTS)
                .setStreamHandler(new EventChannel.StreamHandler() {
                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        eventSink = events;
                        Log.d("FlutterSMS", "EventChannel connected.");
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        eventSink = null;
                        Log.d("FlutterSMS", "EventChannel disconnected.");
                    }
                });

        // Volume Method channel - for getting current volume if needed
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), VOLUME_CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    if (call.method.equals("getCurrentVolume")) {
                        int currentVolume = audioManager.getStreamVolume(AudioManager.STREAM_MUSIC);
                        int maxVolume = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC);
                        float volumePercent = (currentVolume * 100.0f) / maxVolume;
                        result.success(volumePercent);
                    } else {
                        result.notImplemented();
                    }
                });
    }

    private void setupVolumeReceiver() {
        volumeReceiver = new BroadcastReceiver() {
            @Override
            public void onReceive(Context context, Intent intent) {
                if ("android.media.VOLUME_CHANGED_ACTION".equals(intent.getAction())) {
                    // Get the current volume level
                    int currentVolume = audioManager.getStreamVolume(AudioManager.STREAM_MUSIC);
                    int maxVolume = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC);

                    // Calculate percentage
                    float volumePercent = (currentVolume * 100.0f) / maxVolume;

                    Log.d("VolumeWatcher", "Volume changed: " + currentVolume + " (" + volumePercent + "%)");

                    // Send the volume level to Flutter
                    if (getFlutterEngine() != null) {
                        new MethodChannel(getFlutterEngine().getDartExecutor().getBinaryMessenger(), VOLUME_CHANNEL)
                                .invokeMethod("volumeChanged", volumePercent);
                    }
                }
            }
        };

        // Register the receiver to listen for volume changes
        IntentFilter filter = new IntentFilter();
        filter.addAction("android.media.VOLUME_CHANGED_ACTION");
        registerReceiver(volumeReceiver, filter);
        Log.d("VolumeWatcher", "Volume receiver registered.");
    }

    private void startSmsReceiver() {
        if (smsReceiver != null) return;

        smsReceiver = new BroadcastReceiver() {
            @Override
            public void onReceive(Context context, Intent intent) {
                if (Telephony.Sms.Intents.SMS_RECEIVED_ACTION.equals(intent.getAction())) {
                    for (SmsMessage smsMessage : Telephony.Sms.Intents.getMessagesFromIntent(intent)) {
                        String sender = smsMessage.getOriginatingAddress();
                        String body = smsMessage.getMessageBody();

                        Log.d("SmsReceiver", "SMS received from: " + sender);
                        Log.d("SmsReceiver", "SMS body: " + body);

                        if (eventSink != null) {
                            Map<String, Object> message = new HashMap<>();
                            message.put("address", sender);
                            message.put("body", body);
                            eventSink.success(message);
                        }
                    }
                }
            }
        };

        IntentFilter filter = new IntentFilter(Telephony.Sms.Intents.SMS_RECEIVED_ACTION);
        registerReceiver(smsReceiver, filter);
        Log.d("FlutterSMS", "SMS receiver registered.");
    }

    private void stopSmsReceiver() {
        if (smsReceiver != null) {
            unregisterReceiver(smsReceiver);
            smsReceiver = null;
            Log.d("FlutterSMS", "SMS receiver unregistered.");
        }
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();

        // Unregister the SMS receiver
        if (smsReceiver != null) {
            unregisterReceiver(smsReceiver);
            smsReceiver = null;
        }

        // Unregister the volume receiver
        if (volumeReceiver != null) {
            unregisterReceiver(volumeReceiver);
            volumeReceiver = null;
        }

        Log.d("MainActivity", "All receivers unregistered.");
    }
}