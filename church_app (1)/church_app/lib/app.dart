// lib/app.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'router/app_router.dart';

/// Raiz do app. Os providers de conteúdo (EventProvider, CellProvider etc.)
/// já são declarados no main.dart para acesso global.
/// Aqui apenas montamos o MaterialApp.router com temas e roteamento.
class ChurchApp extends StatelessWidget {
  const ChurchApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final authProvider = context.read<AuthProvider>();
    final fontScale = themeProvider.fontScale;

    final router = AppRouter.createRouter(authProvider);

    return MaterialApp.router(
      title: 'Church App',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.materialThemeMode,
      theme: AppTheme.lightTheme(fontScale),
      darkTheme: AppTheme.darkTheme(fontScale),
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(fontScale),
        ),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
