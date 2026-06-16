// lib/screens/admin/dashboard_web.dart
// ═════════════════════════════════════════════════════════════════════════════
// DASHBOARD ADMINISTRATIVO PARA WEB
//
// Exemplo de página web que integra sincronização de dados
// TODO: {SERVIDOR} Adaptar endpoints de sincronização quando servidor estiver pronto
// ═════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/sync_provider.dart';
import '../../web/web_app.dart';
import '../../widgets/sync_status_widget.dart';

class DashboardWeb extends StatefulWidget {
  const DashboardWeb({Key? key}) : super(key: key);

  @override
  State<DashboardWeb> createState() => _DashboardWebState();
}

class _DashboardWebState extends State<DashboardWeb> {
  @override
  void initState() {
    super.initState();
    // TODO: {SERVIDOR} Chamar sincronização ao abrir dashboard
    // Future.microtask(() {
    //   context.read<SyncProvider>().syncNow();
    // });
  }

  @override
  Widget build(BuildContext context) {
    return WebLayout(
      appBar: WebAppBar(
        title: 'Dashboard - Church App',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: SyncStatusWidget(),
            ),
          ),
        ],
      ),
      showSidebar: true,
      sidebar: _buildSidebar(context),
      child: _buildContent(context),
    );
  }

  /// Sidebar com navegação
  Widget _buildSidebar(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        _sidebarItem(
          context,
          icon: Icons.home,
          label: 'Dashboard',
          onTap: () {},
        ),
        _sidebarItem(
          context,
          icon: Icons.people,
          label: 'Membros',
          onTap: () {},
        ),
        _sidebarItem(
          context,
          icon: Icons.event,
          label: 'Eventos',
          onTap: () {},
        ),
        _sidebarItem(
          context,
          icon: Icons.groups,
          label: 'Células',
          onTap: () {},
        ),
        _sidebarItem(
          context,
          icon: Icons.article,
          label: 'Posts',
          onTap: () {},
        ),
        const Divider(),
        _sidebarItem(
          context,
          icon: Icons.sync,
          label: 'Status de Sincronização',
          onTap: () => _showSyncStatus(context),
        ),
        _sidebarItem(
          context,
          icon: Icons.settings,
          label: 'Configurações',
          onTap: () {},
        ),
      ],
    );
  }

  /// Item da sidebar
  Widget _sidebarItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: onTap,
      hoverColor: Colors.grey[100],
    );
  }

  /// Conteúdo principal
  Widget _buildContent(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título
          Text(
            'Dashboard Administrativo',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),

          // Status de sincronização (destaque)
          SyncStatusWidget(
            showDetails: true,
            isCompact: false,
          ),
          const SizedBox(height: 24),

          // Cards de resumo
          ResponsiveGrid(
            children: [
              _buildStatCard(
                context,
                title: 'Membros Ativos',
                value: '1.234',
                icon: Icons.people,
                color: Colors.blue,
              ),
              _buildStatCard(
                context,
                title: 'Eventos Próximos',
                value: '5',
                icon: Icons.event,
                color: Colors.green,
              ),
              _buildStatCard(
                context,
                title: 'Células Ativas',
                value: '12',
                icon: Icons.groups,
                color: Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Seção de sincronização
          _buildSyncSection(context),
          const SizedBox(height: 24),

          // Tabela de mudanças pendentes
          _buildPendingChangesTable(context),
        ],
      ),
    );
  }

  /// Card de estatísticas
  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return ResponsiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ],
      ),
    );
  }

  /// Seção de sincronização com botões de ação
  Widget _buildSyncSection(BuildContext context) {
    return Consumer<SyncProvider>(
      builder: (context, syncProvider, child) {
        return ResponsiveCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sincronização de Dados',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _syncNow(context),
                    icon: const Icon(Icons.cloud_upload),
                    label: const Text('Sincronizar Agora'),
                  ),
                  const SizedBox(width: 12),
                  if (syncProvider.hasUnsyncedChanges)
                    Chip(
                      label: Text(
                        '${syncProvider.pendingChangesCount} mudanças',
                      ),
                      backgroundColor: Colors.orange[100],
                    ),
                  const SizedBox(width: 12),
                  if (syncProvider.lastSyncTime != null)
                    Text(
                      'Última sincronização: ${syncProvider.statusMessage}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Tabela de mudanças pendentes
  Widget _buildPendingChangesTable(BuildContext context) {
    return Consumer<SyncProvider>(
      builder: (context, syncProvider, child) {
        if (!syncProvider.hasUnsyncedChanges) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                'Nenhuma mudança pendente',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey,
                    ),
              ),
            ),
          );
        }

        return ResponsiveCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mudanças Pendentes',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Tipo')),
                    DataColumn(label: Text('ID')),
                    DataColumn(label: Text('Operação')),
                    DataColumn(label: Text('Data')),
                  ],
                  rows: syncProvider.pendingSyncs
                      .map(
                        (sync) => DataRow(
                          cells: [
                            DataCell(Text(sync.entityType)),
                            DataCell(Text(sync.entityId.toString())),
                            DataCell(
                              Chip(
                                label: Text(sync.operation.name),
                                backgroundColor:
                                    _getOperationColor(sync.operation),
                              ),
                            ),
                            DataCell(
                              Text(
                                sync.createdAt.toString().split('.')[0],
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Cor baseada na operação
  Color _getOperationColor(SyncOperation operation) {
    switch (operation) {
      case SyncOperation.create:
        return Colors.green[100]!;
      case SyncOperation.update:
        return Colors.blue[100]!;
      case SyncOperation.delete:
        return Colors.red[100]!;
    }
  }

  /// Sincronizar agora
  Future<void> _syncNow(BuildContext context) async {
    final syncProvider = context.read<SyncProvider>();
    try {
      await syncProvider.syncNow();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sincronização iniciada'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Mostrar status de sincronização em diálogo
  void _showSyncStatus(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Status de Sincronização'),
        content: const SyncStatusWidget(showDetails: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}
