// lib/core/platform_config.dart
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

/// Configuração de plataforma para adaptar o app mobile/web
class PlatformConfig {
  /// Detecta se está rodando em web
  static bool get isWeb => kIsWeb;

  /// Detecta se está rodando em mobile (Android/iOS)
  static bool get isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Detecta se está rodando em desktop
  static bool get isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  /// Retorna o tamanho máximo de largura para layout responsivo
  static double get maxContentWidth => isWeb ? 1200 : double.infinity;

  /// Retorna o padding padrão para cada plataforma
  static double get defaultPadding => isWeb ? 24.0 : 16.0;

  /// Determina se deve usar localStorage (web) ou secure_storage (mobile)
  static bool get useLocalStorage => isWeb;

  /// Retorna a URL base da API
  static String get apiBaseUrl {
    // TODO: Alterar para seu servidor quando estiver em produção
    if (kDebugMode) {
      return 'http://localhost:3000/api';
    }
    return 'https://seu-api-backend.com/api';
  }

  /// Timeout para requisições HTTP
  static const Duration httpTimeout = Duration(seconds: 30);

  /// Configurações de sincronização
  static const Duration syncInterval = Duration(minutes: 5);
  static const int maxSyncRetries = 3;
  static const Duration syncRetryDelay = Duration(seconds: 5);
}
