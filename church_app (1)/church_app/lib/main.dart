// lib/main.dart
import 'package:drift/drift.dart' show Value;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'data/local/database.dart';
import 'data/remote/api_service.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/content_provider.dart';
import 'providers/theme_provider.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/session_service.dart';
import 'app.dart';

// =============================================================================
// HORÁRIOS DE CULTO PADRÃO
// Edite esta lista para adicionar, remover ou alterar os horários.
// dayIndex: 0=Domingo  1=Segunda  2=Terça  3=Quarta
//           4=Quinta   5=Sexta    6=Sábado
// =============================================================================
const _defaultSchedules = [
  _Schedule(dayIndex: 2, time: '19:00', name: 'Culto de Terça-feira'),
  _Schedule(dayIndex: 6, time: '19:00', name: 'Culto de Sábado'),
  _Schedule(dayIndex: 0, time: '19:00', name: 'Culto de Domingo'),
];
// =============================================================================

class _Schedule {
  final int dayIndex;
  final String time;
  final String name;
  const _Schedule({
    required this.dayIndex,
    required this.time,
    required this.name,
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ── Orientação ────────────────────────────────────────────────────────────
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── Status bar ────────────────────────────────────────────────────────────
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // ── Locale pt-BR para datas ───────────────────────────────────────────────
  await initializeDateFormatting('pt_BR', null);

  // ── Banco de dados local ──────────────────────────────────────────────────
  final db = AppDatabase();

  // ── Serviços ──────────────────────────────────────────────────────────────
  final sessionService = SessionService();
  final authService = AuthService(db: db, sessionService: sessionService);
  final notificationService = NotificationService(db);
  await notificationService.initialize();

  // ── Usuário de teste — REMOVER ANTES DE PUBLICAR ──────────────────────────
  const testEmail = 'souadmin123@gmail.com';
  const testPassword = '123456';
  final existingAdmin = await db.userDao.getUserByEmail(testEmail);
  int seedUserId = 1;
  if (existingAdmin == null) {
    final result = await authService.register(
      name: 'Admin Teste',
      email: testEmail,
      password: testPassword,
      role: 'admin',
    );
    seedUserId = result.user?.id ?? 1;
  } else {
    seedUserId = existingAdmin.id;
  }
  // ─────────────────────────────────────────────────────────────────────────

  // ── Horários de culto padrão (inseridos apenas uma vez) ───────────────────
  final existingSchedules = await db.worshipScheduleDao.getAllSchedules();
  if (existingSchedules.isEmpty) {
    for (final s in _defaultSchedules) {
      await db.worshipScheduleDao.insertSchedule(
        WorshipSchedulesCompanion(
          dayIndex: Value(s.dayIndex),
          time: Value(s.time),
          name: Value(s.name),
          isActive: const Value(true),
          createdBy: Value(seedUserId),
        ),
      );
    }
  }
  // ─────────────────────────────────────────────────────────────────────────

  // ── Providers ─────────────────────────────────────────────────────────────
  final themeProvider = ThemeProvider();
  await themeProvider.loadPreferences();

  final authProvider = AuthProvider(authService: authService, db: db);

  runApp(
    MultiProvider(
      providers: [
        // ── Instâncias únicas ─────────────────────────────────────────────
        Provider<AppDatabase>.value(value: db),
        Provider<ApiService>(create: (_) => ApiService()),
        Provider<SessionService>.value(value: sessionService),
        Provider<NotificationService>.value(value: notificationService),

        // ── Providers reativos ────────────────────────────────────────────
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),

        // Os providers de conteúdo são criados dentro do ChurchApp
        // para garantir acesso ao AppDatabase via context.read()
        ChangeNotifierProvider(
          create: (ctx) => EventProvider(ctx.read<AppDatabase>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => CellProvider(ctx.read<AppDatabase>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => PostProvider(ctx.read<AppDatabase>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => NotificationProvider(ctx.read<AppDatabase>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => WorshipScheduleProvider(ctx.read<AppDatabase>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => MemberProvider(ctx.read<AppDatabase>()),
        ),
      ],
      child: const ChurchApp(),
    ),
  );
}
