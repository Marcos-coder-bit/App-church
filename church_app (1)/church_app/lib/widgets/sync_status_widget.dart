// lib/widgets/sync_status_widget.dart
// ═════════════════════════════════════════════════════════════════════════════
// WIDGET DE STATUS DE SINCRONIZAÇÃO
//
// Exibe o status da sincronização na UI com indicador visual
// Use em qualquer lugar do app para mostrar sincronização
// ═════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sync_provider.dart';

class SyncStatusWidget extends StatelessWidget {
  final bool showDetails;
  final bool isCompact;

  const SyncStatusWidget({
    Key? key,
    this.showDetails = false,
    this.isCompact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<SyncProvider>(
      builder: (context, syncProvider, child) {
        if (isCompact) {
          return _buildCompact(context, syncProvider);
        }
        return _buildFull(context, syncProvider);
      },
    );
  }

  /// Versão compacta (ícone + tooltip)
  Widget _buildCompact(BuildContext context, SyncProvider syncProvider) {
    IconData icon;
    Color color;

    switch (syncProvider.syncStatus) {
      case SyncStatus.idle:
        icon = Icons.cloud_done;
        color = Colors.grey;
        break;
      case SyncStatus.syncing:
        icon = Icons.cloud_sync;
        color = Colors.orange;
        break;
      case SyncStatus.paused:
        icon = Icons.cloud_off;
        color = Colors.red;
        break;
      case SyncStatus.error:
        icon = Icons.cloud_off;
        color = Colors.red;
        break;
      case SyncStatus.success:
        icon = Icons.cloud_done;
        color = Colors.green;
        break;
    }

    return Tooltip(
      message: syncProvider.statusMessage,
      child: GestureDetector(
        onTap: () => _showSyncDialog(context, syncProvider),
        child: Icon(
          icon,
          color: color,
          size: 24,
        ),
      ),
    );
  }

  /// Versão completa com detalhes
  Widget _buildFull(BuildContext context, SyncProvider syncProvider) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título
          Text(
            'Status de Sincronização',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),

          // Status com ícone
          Row(
            children: [
              _buildStatusIndicator(syncProvider),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      syncProvider.statusMessage,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (syncProvider.hasUnsyncedChanges)
                      Text(
                        '${syncProvider.pendingChangesCount} mudanças pendentes',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.orange,
                            ),
                      ),
                  ],
                ),
              ),
              if (syncProvider.hasUnsyncedChanges)
                ElevatedButton.icon(
                  onPressed: () => _syncNow(context),
                  icon: const Icon(Icons.sync),
                  label: const Text('Sincronizar'),
                ),
            ],
          ),

          // Informações adicionais
          if (showDetails) ...[
            const SizedBox(height: 12),
            _buildDetailsSection(context, syncProvider),
          ],
        ],
      ),
    );
  }

  /// Indicador visual de status
  Widget _buildStatusIndicator(SyncProvider syncProvider) {
    IconData icon;
    Color color;

    switch (syncProvider.syncStatus) {
      case SyncStatus.idle:
        icon = Icons.cloud_done;
        color = Colors.grey;
        break;
      case SyncStatus.syncing:
        icon = Icons.cloud_sync;
        color = Colors.orange;
        break;
      case SyncStatus.paused:
        icon = Icons.cloud_off;
        color = Colors.red;
        break;
      case SyncStatus.error:
        icon = Icons.cloud_off;
        color = Colors.red;
        break;
      case SyncStatus.success:
        icon = Icons.cloud_done;
        color = Colors.green;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  /// Seção de detalhes
  Widget _buildDetailsSection(BuildContext context, SyncProvider syncProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(),
        const SizedBox(height: 8),
        Text(
          'Detalhes',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        _detailRow(context, 'Última sincronização',
            syncProvider.lastSyncTime?.toString() ?? 'Nunca'),
        if (syncProvider.hasError)
          _detailRow(context, 'Erro', syncProvider.lastError ?? 'Desconhecido'),
        _detailRow(context, 'Mudanças pendentes',
            '${syncProvider.pendingChangesCount}'),
      ],
    );
  }

  /// Linha de detalhe
  Widget _detailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Diálogo de detalhes
  void _showSyncDialog(BuildContext context, SyncProvider syncProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Status de Sincronização'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: ${syncProvider.statusMessage}'),
            const SizedBox(height: 8),
            Text('Mudanças pendentes: ${syncProvider.pendingChangesCount}'),
            const SizedBox(height: 8),
            if (syncProvider.lastSyncTime != null)
              Text(
                'Última sincronização: ${syncProvider.lastSyncTime}',
                overflow: TextOverflow.ellipsis,
              ),
            if (syncProvider.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Erro: ${syncProvider.lastError}',
                  style: const TextStyle(color: Colors.red),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
        actions: [
          if (syncProvider.hasUnsyncedChanges)
            ElevatedButton.icon(
              onPressed: () {
                _syncNow(context);
                Navigator.pop(context);
              },
              icon: const Icon(Icons.sync),
              label: const Text('Sincronizar'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  /// Inicia sincronização
  Future<void> _syncNow(BuildContext context) async {
    final syncProvider = context.read<SyncProvider>();
    try {
      await syncProvider.syncNow();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sincronização iniciada'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
