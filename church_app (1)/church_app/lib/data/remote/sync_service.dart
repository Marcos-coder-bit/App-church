// lib/data/remote/sync_service.dart
// ═════════════════════════════════════════════════════════════════════════════
// SERVIÇO DE SINCRONIZAÇÃO LOCAL-ONLINE
//
// Este serviço gerencia a sincronização bidirecional entre:
// - Banco de dados local (Drift/SQLite)
// - Servidor remoto (referência: {BASE_URL}/api/sync)
//
// O servidor ainda não existe. Quando implementar, configure:
// - {BASE_URL}: URL do seu backend (ex: https://api.church.com)
// - {API_VERSION}: v1, v2, etc.
//
// ═════════════════════════════════════════════════════════════════════════════

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../local/database.dart';
import '../../core/platform_config.dart';

/// Tipos de operação sincronizáveis
enum SyncOperation { create, update, delete }

/// Status da sincronização
enum SyncStatus { idle, syncing, paused, error, success }

/// Representa uma operação de sincronização pendente
class PendingSync {
  final String entityType; // 'user', 'event', 'post', 'cell'
  final int entityId;
  final SyncOperation operation;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  bool isProcessed = false;

  PendingSync({
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.data,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'entity_type': entityType,
        'entity_id': entityId,
        'operation': operation.name.toUpperCase(),
        'data': data,
        'local_timestamp': createdAt.toIso8601String(),
      };
}

/// Resultado de um conflito de sincronização
class ConflictResolution {
  final String entityType;
  final int entityId;
  final Map<String, dynamic> localVersion;
  final Map<String, dynamic> serverVersion;
  final String strategy; // 'local_wins', 'server_wins', 'merged'

  ConflictResolution({
    required this.entityType,
    required this.entityId,
    required this.localVersion,
    required this.serverVersion,
    required this.strategy,
  });
}

class SyncService extends ChangeNotifier {
  final AppDatabase _db;
  final http.Client _httpClient;

  // Status de sincronização
  SyncStatus _status = SyncStatus.idle;
  String? _lastError;
  DateTime? _lastSyncTime;

  // Fila de operações pendentes
  final List<PendingSync> _pendingSyncs = [];

  // Timer para sincronização automática
  Timer? _autoSyncTimer;

  SyncService({
    required AppDatabase database,
    http.Client? httpClient,
  })  : _db = database,
        _httpClient = httpClient ?? http.Client() {
    _initializeAutoSync();
  }

  // ═════════════════════════════════════════════════════════════════════════
  // GETTERS PÚBLICOS
  // ═════════════════════════════════════════════════════════════════════════

  SyncStatus get status => _status;
  String? get lastError => _lastError;
  DateTime? get lastSyncTime => _lastSyncTime;
  List<PendingSync> get pendingSyncs => List.unmodifiable(_pendingSyncs);
  bool get hasUnsyncedChanges => _pendingSyncs.isNotEmpty;

  // ═════════════════════════════════════════════════════════════════════════
  // INICIALIZAÇÃO
  // ═════════════════════════════════════════════════════════════════════════

  void _initializeAutoSync() {
    // TODO: {SERVIDOR} Ativar quando backend estiver disponível
    // Sincroniza automaticamente a cada 5 minutos
    // _autoSyncTimer = Timer.periodic(
    //   PlatformConfig.syncInterval,
    //   (_) => performSync(),
    // );
    if (kDebugMode) {
      print('⏸️  Auto-sync desativado - aguardando servidor...');
    }
  }

  // ═════════════════════════════════════════════════════════════════════════
  // SINCRONIZAÇÃO PULL (Baixar dados do servidor)
  // ═════════════════════════════════════════════════════════════════════════

  /// Baixa as mudanças do servidor desde a última sincronização
  ///
  /// Endpoint: POST {BASE_URL}/api/v1/sync/pull
  /// Body: { "last_sync": "2024-01-15T10:30:00Z", "user_id": 1 }
  /// Response: {
  ///   "success": true,
  ///   "users": [...],
  ///   "events": [...],
  ///   "posts": [...],
  ///   "cells": [...],
  ///   "deletions": { "events": [id1, id2], ... },
  ///   "server_timestamp": "2024-01-15T11:00:00Z"
  /// }
  Future<void> pullFromServer() async {
    try {
      _updateStatus(SyncStatus.syncing);

      // TODO: {SERVIDOR} Implementar endpoint POST /api/v1/sync/pull
      const endpoint = '/sync/pull';
      final lastSync =
          _lastSyncTime ?? DateTime.now().subtract(Duration(days: 30));

      final response = await _makeRequest(
        'POST',
        endpoint,
        body: {
          'last_sync': lastSync.toIso8601String(),
          'user_id': 1, // TODO: Obter ID do usuário autenticado
        },
      );

      if (response['success'] != true) {
        throw Exception('Erro ao fazer pull: ${response['error']}');
      }

      // Atualizar banco local com dados do servidor
      await _processPullResponse(response);

      _lastSyncTime = DateTime.parse(
          response['server_timestamp'] ?? DateTime.now().toIso8601String());
      _updateStatus(SyncStatus.success);

      if (kDebugMode) {
        print('✅ Pull concluído com sucesso');
      }
    } catch (e) {
      _lastError = e.toString();
      _updateStatus(SyncStatus.error);
      if (kDebugMode) {
        print('❌ Erro no pull: $e');
      }
      rethrow;
    }
  }

  /// Processa a resposta do servidor e atualiza o banco local
  Future<void> _processPullResponse(Map<String, dynamic> response) async {
    // TODO: {SERVIDOR} Implementar e testar com dados reais

    // Exemplo de processamento:
    // 1. Usuários
    final users = response['users'] as List? ?? [];
    // TODO: await _db.userDao.updateMultiple(users);

    // 2. Eventos
    final events = response['events'] as List? ?? [];
    // TODO: await _db.eventDao.updateMultiple(events);

    // 3. Posts
    final posts = response['posts'] as List? ?? [];
    // TODO: await _db.postDao.updateMultiple(posts);

    // 4. Células
    final cells = response['cells'] as List? ?? [];
    // TODO: await _db.cellDao.updateMultiple(cells);

    // 5. Deletions (apagar localmente)
    final deletions = response['deletions'] as Map? ?? {};
    // TODO: await _processDeletedItems(deletions);

    notifyListeners();
  }

  // ═════════════════════════════════════════════════════════════════════════
  // SINCRONIZAÇÃO PUSH (Enviar dados para o servidor)
  // ═════════════════════════════════════════════════════════════════════════

  /// Envia mudanças locais para o servidor
  ///
  /// Endpoint: POST {BASE_URL}/api/v1/sync/push
  /// Body: {
  ///   "user_id": 1,
  ///   "changes": [
  ///     {
  ///       "entity_type": "event",
  ///       "entity_id": 5,
  ///       "operation": "CREATE",
  ///       "data": {...},
  ///       "local_timestamp": "2024-01-15T10:30:00Z"
  ///     }
  ///   ]
  /// }
  /// Response: {
  ///   "success": true,
  ///   "synced": [
  ///     { "entity_type": "event", "local_id": 5, "server_id": 105 }
  ///   ],
  ///   "conflicts": [...]
  /// }
  Future<void> pushToServer() async {
    if (_pendingSyncs.isEmpty) {
      if (kDebugMode) {
        print('ℹ️  Nenhuma mudança para sincronizar');
      }
      return;
    }

    try {
      _updateStatus(SyncStatus.syncing);

      // TODO: {SERVIDOR} Implementar endpoint POST /api/v1/sync/push
      const endpoint = '/sync/push';

      final changesJson = _pendingSyncs.map((s) => s.toJson()).toList();

      final response = await _makeRequest(
        'POST',
        endpoint,
        body: {
          'user_id': 1, // TODO: Obter ID do usuário autenticado
          'changes': changesJson,
        },
      );

      if (response['success'] != true) {
        throw Exception('Erro ao fazer push: ${response['error']}');
      }

      // Processar resposta
      await _processPushResponse(response);

      _updateStatus(SyncStatus.success);
      if (kDebugMode) {
        print('✅ Push concluído com sucesso');
      }
    } catch (e) {
      _lastError = e.toString();
      _updateStatus(SyncStatus.error);

      // Retentar em caso de falha
      _scheduleRetry();

      if (kDebugMode) {
        print('❌ Erro no push: $e');
      }
      rethrow;
    }
  }

  /// Processa a resposta do push
  Future<void> _processPushResponse(Map<String, dynamic> response) async {
    // TODO: {SERVIDOR} Implementar retorno com IDs sincronizadas

    final synced = response['synced'] as List? ?? [];
    for (final sync in synced) {
      final entityType = sync['entity_type'];
      final localId = sync['local_id'];
      final serverId = sync['server_id'];

      // TODO: Atualizar IDs locais para IDs do servidor
      // await _db.updateServerIds(entityType, localId, serverId);

      // Remover da fila
      _pendingSyncs.removeWhere(
        (s) => s.entityType == entityType && s.entityId == localId,
      );
    }

    // Tratar conflitos
    final conflicts = response['conflicts'] as List? ?? [];
    if (conflicts.isNotEmpty) {
      await _handleConflicts(conflicts);
    }

    notifyListeners();
  }

  // ═════════════════════════════════════════════════════════════════════════
  // RESOLUÇÃO DE CONFLITOS
  // ═════════════════════════════════════════════════════════════════════════

  /// Resolve conflitos entre versão local e servidor
  ///
  /// Endpoint: POST {BASE_URL}/api/v1/sync/resolve-conflict
  /// Body: {
  ///   "entity_type": "event",
  ///   "entity_id": 5,
  ///   "resolution_strategy": "server_wins",
  ///   "resolved_version": {...}
  /// }
  Future<void> _handleConflicts(List<dynamic> conflicts) async {
    // TODO: {SERVIDOR} Implementar lógica de resolução

    for (final conflict in conflicts) {
      final entityType = conflict['entity_type'];
      final entityId = conflict['entity_id'];
      final localVersion = conflict['local_version'];
      final serverVersion = conflict['server_version'];

      // Estratégia padrão: servidor vence (para dados críticos)
      // Você pode alterar com: local_wins, merged, manual
      const strategy = 'server_wins';

      try {
        final response = await _makeRequest(
          'POST',
          '/sync/resolve-conflict',
          body: {
            'entity_type': entityType,
            'entity_id': entityId,
            'local_version': localVersion,
            'server_version': serverVersion,
            'resolution_strategy': strategy,
          },
        );

        if (response['success'] == true) {
          // Aplicar resolução localmente
          // TODO: await _applyConflictResolution(response['resolved_version']);
          if (kDebugMode) {
            print('✅ Conflito resolvido: $entityType #$entityId');
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Erro ao resolver conflito: $e');
        }
      }
    }
  }

  // ═════════════════════════════════════════════════════════════════════════
  // RASTREAMENTO DE MUDANÇAS
  // ═════════════════════════════════════════════════════════════════════════

  /// Registra uma mudança local para sincronização posterior
  void recordChange({
    required String entityType,
    required int entityId,
    required SyncOperation operation,
    required Map<String, dynamic> data,
  }) {
    final pendingSync = PendingSync(
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      data: data,
      createdAt: DateTime.now(),
    );

    _pendingSyncs.add(pendingSync);
    notifyListeners();

    if (kDebugMode) {
      print(
          '📝 Mudança registrada: $entityType #$entityId (${operation.name})');
    }
  }

  // ═════════════════════════════════════════════════════════════════════════
  // SINCRONIZAÇÃO BIDIRECIONAL COMPLETA
  // ═════════════════════════════════════════════════════════════════════════

  /// Executa sincronização completa: pull + push
  Future<void> performSync() async {
    try {
      // 1. Baixar atualizações do servidor
      await pullFromServer();

      // 2. Enviar mudanças locais
      await pushToServer();

      if (kDebugMode) {
        print('🔄 Sincronização completa concluída');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Sincronização falhou: $e');
      }
      _lastError = e.toString();
      _updateStatus(SyncStatus.error);
    }
  }

  // ═════════════════════════════════════════════════════════════════════════
  // UTILITÁRIOS DE REQUISIÇÕES HTTP
  // ═════════════════════════════════════════════════════════════════════════

  /// Faz requisição HTTP para o servidor
  ///
  /// TODO: {SERVIDOR} Configure BASE_URL em lib/core/platform_config.dart
  Future<Map<String, dynamic>> _makeRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    // TODO: {SERVIDOR} Alterar quando servidor estiver disponível
    if (!kDebugMode) {
      throw Exception('Servidor ainda não configurado');
    }

    final baseUrl = PlatformConfig.apiBaseUrl;
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // TODO: Adicionar token JWT quando implementar autenticação
      // 'Authorization': 'Bearer $token',
    };

    try {
      http.Response response;

      switch (method) {
        case 'GET':
          response = await _httpClient
              .get(url, headers: headers)
              .timeout(PlatformConfig.httpTimeout);
          break;
        case 'POST':
          response = await _httpClient
              .post(
                url,
                headers: headers,
                body: jsonEncode(body ?? {}),
              )
              .timeout(PlatformConfig.httpTimeout);
          break;
        case 'PUT':
          response = await _httpClient
              .put(
                url,
                headers: headers,
                body: jsonEncode(body ?? {}),
              )
              .timeout(PlatformConfig.httpTimeout);
          break;
        case 'DELETE':
          response = await _httpClient
              .delete(url, headers: headers)
              .timeout(PlatformConfig.httpTimeout);
          break;
        default:
          throw Exception('Método HTTP desconhecido: $method');
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
          'Erro HTTP ${response.statusCode}: ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Erro na requisição HTTP: $e');
    }
  }

  // ═════════════════════════════════════════════════════════════════════════
  // GERENCIAMENTO DE ESTADO
  // ═════════════════════════════════════════════════════════════════════════

  void _updateStatus(SyncStatus newStatus) {
    _status = newStatus;
    notifyListeners();
  }

  void _scheduleRetry() {
    // TODO: Implementar retry exponencial com backoff
    // Tenta novamente em 5, 10, 15 segundos
  }

  @override
  void dispose() {
    _autoSyncTimer?.cancel();
    _httpClient.close();
    super.dispose();
  }
}
