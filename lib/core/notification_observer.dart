import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

abstract class NotificationObserver {
  void onNotificationReceived(NotificationData data);
}

class NotificationData {
  final String title;
  final String body;
  final String? fromUserId;
  final String? transactionId;
  final DateTime timestamp;
  final Map<String, dynamic>? payload;

  NotificationData({
    required this.title,
    required this.body,
    this.fromUserId,
    this.transactionId,
    this.payload,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory NotificationData.fromMap(Map<String, dynamic> map) {
    return NotificationData(
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      fromUserId: map['fromUserId'],
      transactionId: map['transactionId'],
      payload: map['payload'] as Map<String, dynamic>?,
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'fromUserId': fromUserId,
      'transactionId': transactionId,
      'payload': payload,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final List<NotificationObserver> _observers = [];

  Future<void> initialize() async {
    await _requestPermissions();
    await _getToken();
    _setupForegroundHandler();
    _setupBackgroundHandler();
  }

  Future<void> _requestPermissions() async {
    try {
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      debugPrint('Erreur demande permissions notifications: $e');
    }
  }

  Future<String?> _getToken() async {
    try {
      final token = await _messaging.getToken();
      debugPrint('FCM Token: $token');
      return token;
    } catch (e) {
      debugPrint('Erreur récupération token FCM: $e');
      return null;
    }
  }

  void _setupForegroundHandler() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Message reçu en foreground: ${message.messageId}');
      _handleMessage(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Message ouvrant l\'app: ${message.messageId}');
      _handleMessage(message);
    });

    _messaging.onTokenRefresh.listen((String token) {
      debugPrint('Token FCM rafraîchi: $token');
    });
  }

  void _setupBackgroundHandler() {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  void _handleMessage(RemoteMessage message) {
    final notification = message.notification;
    final data = message.data;

    if (notification != null) {
      debugPrint('Notification: ${notification.title} - ${notification.body}');

      final notificationData = NotificationData(
        title: notification.title ?? '',
        body: notification.body ?? '',
        transactionId: data['transactionId'],
        payload: data,
      );

      _notifyObservers(notificationData);
    }
  }

  void registerObserver(NotificationObserver observer) {
    _observers.add(observer);
  }

  void unregisterObserver(NotificationObserver observer) {
    _observers.remove(observer);
  }

  void _notifyObservers(NotificationData data) {
    for (final observer in _observers) {
      observer.onNotificationReceived(data);
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      debugPrint('Abonné au topic: $topic');
    } catch (e) {
      debugPrint('Erreur abonnement topic $topic: $e');
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      debugPrint('Désabonné du topic: $topic');
    } catch (e) {
      debugPrint('Erreur désabonnement topic $topic: $e');
    }
  }

  Future<String?> getToken() async {
    return await _messaging.getToken();
  }

  Future<NotificationSettings> getNotificationSettings() async {
    return await _messaging.getNotificationSettings();
  }

  Future<void> deleteToken() async {
    await _messaging.deleteToken();
  }

  bool get isSupported =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('Message en arrière-plan: ${message.messageId}');
}
