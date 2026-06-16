// lib/services/notification_service.dart
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:drift/drift.dart' show Value;
import '../data/local/database.dart';

// Handler de background (deve ser top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Firebase já foi inicializado no main.dart antes disso ser chamado
  final db = AppDatabase();
  await db.notificationDao.insertNotification(AppNotificationsCompanion(
    title: Value(message.notification?.title ?? 'Nova notificação'),
    body: Value(message.notification?.body ?? ''),
    payload: Value(message.data.isNotEmpty ? message.data.toString() : null),
  ));
  await db.close();
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'church_app_channel',
    'Church App Notificações',
    description: 'Notificações do Church App',
    importance: Importance.high,
    enableVibration: true,
    playSound: true,
  );

  final AppDatabase _db;

  NotificationService(this._db);

  // ── Inicialização ─────────────────────────────────────────────────────────

  Future<void> initialize() async {
    // Configura canal Android
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // Inicializa plugin local
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Solicita permissão
    await _requestPermissions();

    // Configura FCM
    await _configureFcm();
  }

  Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }

    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
  }

  Future<void> _configureFcm() async {
    // Token FCM (para envio de notificações pelo servidor)
    final token = await _fcm.getToken();
    if (token != null) {
      // TODO: enviar token para o servidor Node.js
      // await apiService.post('/users/fcm-token', {'token': token});
    }

    // Mensagens recebidas com app em foreground
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Mensagens recebidas com app em background (ao tocar na notificação)
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Background handler (registrado no main.dart)
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  void _handleForegroundMessage(RemoteMessage message) {
    // Salva no banco
    _db.notificationDao.insertNotification(AppNotificationsCompanion(
      title: Value(message.notification?.title ?? 'Nova notificação'),
      body: Value(message.notification?.body ?? ''),
      payload: Value(message.data.isNotEmpty ? message.data.toString() : null),
    ));

    // Mostra notificação local (porque FCM não exibe no foreground sozinho)
    _showLocalNotification(
      title: message.notification?.title ?? 'Nova notificação',
      body: message.notification?.body ?? '',
      payload: message.data.toString(),
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    // TODO: navegação baseada em payload
    // Ex: if (message.data['route'] == '/events') context.go('/calendar');
  }

  void _onNotificationTap(NotificationResponse response) {
    // TODO: navegação ao tocar em notificação local
  }

  // ── Enviar notificação local ───────────────────────────────────────────────

  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    final details = NotificationDetails(
        android: androidDetails, iOS: darwinDetails);

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      details,
      payload: payload,
    );
  }

  // ── Notificação manual (para testes ou notificações locais) ───────────────

  Future<void> showManualNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    await _db.notificationDao.insertNotification(AppNotificationsCompanion(
      title: Value(title),
      body: Value(body),
      payload: Value(payload),
    ));
    await _showLocalNotification(title: title, body: body, payload: payload);
  }

  // ── Stream de contagem de não lidas ──────────────────────────────────────

  Stream<int> get unreadCountStream =>
      _db.notificationDao.watchUnreadCount();
}
