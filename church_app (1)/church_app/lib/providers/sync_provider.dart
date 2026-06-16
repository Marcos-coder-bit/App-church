// lib/providers/sync_provider.dart
// ═════════════════════════════════════════════════════════════════════════════
// PROVIDER DE SINCRONIZAÇÃO
//
// Gerencia o estado de sincronização da UI, fornecendo informações sobre:
// - Status de sincronização (sincronizando, erro, sucesso)
// - Mudanças pendentes
// - Timestamp da última sincronização
// - Notificações para o usuário
//
// Integração com servidor: quando o backend estiver pronto, este provider
// chamará SyncService para executar sincronizações.
// ═════════════════════════════════════════════════════════════════════════════

import 'package:flutter/foundation.dart';
import '../data/remote/sync_service.dart';

class SyncProvider extends ChangeNotifier {
  final SyncService _syncService;

  SyncProvider(this._syncService) {
    // Escutar mudanças do SyncService
    _syncService.addListener(_onSyncServiceChanged);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // GETTERS PÚBLICOS (expor dados do SyncService)
  // ─────────────────────────────────────────────────────────────────────────

  SyncStatus get syncStatus => _syncService.status;
  String? get lastError => _syncService.lastError;
  DateTime? get lastSyncTime => _syncService.lastSyncTime;
  bool get hasUnsyncedChanges => _syncService.hasUnsyncedChanges;
  int get pendingChangesCount => _syncService.pendingSyncs.length;

  bool get isSyncing => syncStatus == SyncStatus.syncing;
  bool get hasError => syncStatus == SyncStatus.error;
  bool get syncSuccess => syncStatus == SyncStatus.success;

  /// Mensagem amigável sobre o status de sincronização
  String get statusMessage {
    switch (syncStatus) {
      case SyncStatus.idle:
        return 'Pronto para sincronizar';
      case SyncStatus.syncing:
        return 'Sincronizando dados...';
      case SyncStatus.paused:
        return 'Sincronização pausada';
      case SyncStatus.error:
        return 'Erro na sincronização: $lastError';
      case SyncStatus.success:
        final time = lastSyncTime;
        if (time == null) return 'Sincronizado';
        final diff = DateTime.now().difference(time);
        if (diff.inSeconds < 60) {
          return 'Sincronizado agora';
        } else if (diff.inMinutes < 60) {
          return 'Sincronizado há ${diff.inMinutes}m';
        } else if (diff.inHours < 24) {
          return 'Sincronizado há ${diff.inHours}h';
        } else {
          return 'Sincronizado há ${diff.inDays}d';
        }
    }
  }

  /// Cor do status (para exibir no UI)
  /// - Verde: sucesso
  /// - Laranja: sincronizando
  /// - Vermelho: erro
  String get statusColor {
    switch (syncStatus) {
      case SyncStatus.success:
        return '#4CAF50'; // Verde
      case SyncStatus.syncing:
        return '#FF9800'; // Laranja
      case SyncStatus.error:
        return '#F44336'; // Vermelho
      default:
        return '#9E9E9E'; // Cinza
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // AÇÕES PÚBLICAS
  // ─────────────────────────────────────────────────────────────────────────

  /// Inicia sincronização manual
  /// TODO: {SERVIDOR} Este método chamará _syncService.performSync()
  ///       quando o servidor estiver configurado
  Future<void> syncNow() async {
    try {
      if (kDebugMode) {
        print('🔄 Iniciando sincronização manual...');
        print('⚠️  Servidor ainda não está configurado');
        // TODO: Remover print de debug quando implementar servidor
        // Descomente a linha abaixo quando o servidor estiver pronto:
        // await _syncService.performSync();
      }
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('❌ Erro ao sincronizar: $e');
      }
      rethrow;
    }
  }

  /// Cancela sincronização em progresso
  void pauseSync() {
    // TODO: {SERVIDOR} Implementar cancelamento quando necessário
  }

  /// Limpa erro de sincronização
  void clearError() {
    notifyListeners();
  }

  /// Registra uma mudança local
  void recordLocalChange({
    required String entityType,
    required int entityId,
    required SyncOperation operation,
    required Map<String, dynamic> data,
  }) {
    _syncService.recordChange(
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      data: data,
    );
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // LISTENER INTERNO
  // ─────────────────────────────────────────────────────────────────────────

  void _onSyncServiceChanged() {
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // CLEANUP
  // ─────────────────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _syncService.removeListener(_onSyncServiceChanged);
    super.dispose();
  }
}

// Re-exportar enum para uso simplificado
export '../data/remote/sync_service.dart' show SyncStatus, SyncOperation;
