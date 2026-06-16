// lib/core/sync_integration_example.dart
// ═════════════════════════════════════════════════════════════════════════════
// EXEMPLO DE INTEGRAÇÃO: Como Usar o Sistema de Sincronização
//
// Este arquivo mostra exemplos práticos de como integrar o SyncService
// e SyncProvider em seu código.
//
// TODO: {SERVIDOR} Adaptar exemplos com URLs e endpoints do seu servidor
// ═════════════════════════════════════════════════════════════════════════════

// EXEMPLO 1: Inicializar em main.dart
// ─────────────────────────────────────────────────────────────────────────
/*
import 'package:provider/provider.dart';
import 'data/local/database.dart';
import 'data/remote/sync_service.dart';
import 'providers/sync_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ... outras inicializações ...
  
  final db = AppDatabase();
  final syncService = SyncService(database: db);

  runApp(
    MultiProvider(
      providers: [
        // ... outros providers ...
        ChangeNotifierProvider(
          create: (_) => SyncProvider(syncService),
        ),
      ],
      child: const MyApp(),
    ),
  );
}
*/

// ═════════════════════════════════════════════════════════════════════════════

// EXEMPLO 2: Adicionar widget de status à AppBar
// ─────────────────────────────────────────────────────────────────────────
/*
import 'package:flutter/material.dart';
import 'widgets/sync_status_widget.dart';

AppBar buildAppBar(BuildContext context) {
  return AppBar(
    title: const Text('Church App'),
    actions: [
      // Widget compacto de status no AppBar
      Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Center(
          child: SyncStatusWidget(),
        ),
      ),
    ],
  );
}
*/

// ═════════════════════════════════════════════════════════════════════════════

// EXEMPLO 3: Registrar mudança quando usuário cria evento
// ─────────────────────────────────────────────────────────────────────────
/*
import 'package:provider/provider.dart';
import 'providers/sync_provider.dart';
import 'data/remote/sync_service.dart';

Future<void> saveEvent(BuildContext context, Event event) async {
  // Salvar no banco local
  await db.eventDao.insertEvent(event);

  // Registrar mudança para sincronização
  context.read<SyncProvider>().recordLocalChange(
    entityType: 'event',
    entityId: event.id,
    operation: SyncOperation.create,
    data: event.toJson(),
  );

  // Mostrar feedback
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Evento criado e aguardando sincronização'),
    ),
  );
}
*/

// ═════════════════════════════════════════════════════════════════════════════

// EXEMPLO 4: Atualizar evento com sincronização
// ─────────────────────────────────────────────────────────────────────────
/*
Future<void> updateEvent(BuildContext context, Event event) async {
  // Atualizar localmente
  await db.eventDao.updateEvent(event);

  // Registrar para sincronização
  context.read<SyncProvider>().recordLocalChange(
    entityType: 'event',
    entityId: event.id,
    operation: SyncOperation.update,
    data: event.toJson(),
  );
}
*/

// ═════════════════════════════════════════════════════════════════════════════

// EXEMPLO 5: Deletar com sincronização
// ─────────────────────────────────────────────────────────────────────────
/*
Future<void> deleteEvent(BuildContext context, int eventId) async {
  // Deletar localmente
  await db.eventDao.deleteEvent(eventId);

  // Registrar para sincronização
  context.read<SyncProvider>().recordLocalChange(
    entityType: 'event',
    entityId: eventId,
    operation: SyncOperation.delete,
    data: {'id': eventId},
  );
}
*/

// ═════════════════════════════════════════════════════════════════════════════

// EXEMPLO 6: Mostrar status de sincronização em tela
// ─────────────────────────────────────────────────────────────────────────
/*
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/sync_provider.dart';
import 'widgets/sync_status_widget.dart';

class EventListPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eventos'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: SyncStatusWidget(),
            ),
          ),
        ],
      ),
      body: Consumer<SyncProvider>(
        builder: (context, syncProvider, child) {
          // Mostrar aviso se há mudanças não sincronizadas
          if (syncProvider.hasUnsyncedChanges) {
            return Column(
              children: [
                Container(
                  color: Colors.orange[100],
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.orange),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${syncProvider.pendingChangesCount} mudanças aguardando sincronização',
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => syncProvider.syncNow(),
                        child: const Text('Sincronizar'),
                      ),
                    ],
                  ),
                ),
                // Resto do conteúdo...
              ],
            );
          }

          return Container(); // Conteúdo normal
        },
      ),
    );
  }
}
*/

// ═════════════════════════════════════════════════════════════════════════════

// EXEMPLO 7: Usar em formulário com validação
// ─────────────────────────────────────────────────────────────────────────
/*
class EventFormPage extends StatefulWidget {
  @override
  _EventFormPageState createState() => _EventFormPageState();
}

class _EventFormPageState extends State<EventFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Evento')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Título'),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Campo obrigatório' : null,
            ),
            const SizedBox(height: 16),
            Consumer<SyncProvider>(
              builder: (context, syncProvider, child) {
                return ElevatedButton(
                  onPressed: syncProvider.isSyncing
                      ? null // Desabilitar se sincronizando
                      : () => _saveEvent(context),
                  child: const Text('Salvar Evento'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveEvent(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    final event = Event(
      id: DateTime.now().millisecondsSinceEpoch,
      title: _titleController.text,
      // ... outros campos ...
    );

    // Salvar localmente
    await db.eventDao.insertEvent(event);

    // Registrar para sincronização
    context.read<SyncProvider>().recordLocalChange(
      entityType: 'event',
      entityId: event.id,
      operation: SyncOperation.create,
      data: event.toJson(),
    );

    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Evento salvo!'),
        ),
      );
    }
  }
}
*/

// ═════════════════════════════════════════════════════════════════════════════

// EXEMPLO 8: Sincronização automática com listener
// ─────────────────────────────────────────────────────────────────────────
/*
// Em um widget que quer reagir a mudanças de sincronização:

class SyncListenerExample extends StatefulWidget {
  @override
  _SyncListenerExampleState createState() => _SyncListenerExampleState();
}

class _SyncListenerExampleState extends State<SyncListenerExample> {
  late SyncProvider _syncProvider;

  @override
  void initState() {
    super.initState();
    _syncProvider = context.read<SyncProvider>();
    _syncProvider.addListener(_onSyncChanged);
  }

  void _onSyncChanged() {
    if (_syncProvider.syncSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sincronização concluída!'),
          backgroundColor: Colors.green,
        ),
      );
    }
    if (_syncProvider.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro: ${_syncProvider.lastError}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _syncProvider.removeListener(_onSyncChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
*/

// ═════════════════════════════════════════════════════════════════════════════

// EXEMPLO 9: Configuração de URL do servidor
// ─────────────────────────────────────────────────────────────────────────
/*
// Em lib/core/platform_config.dart:

class PlatformConfig {
  static String get apiBaseUrl {
    // TODO: {SERVIDOR} Alterar para seu servidor quando estiver em produção
    
    if (kDebugMode) {
      return 'http://localhost:3000/api'; // Desenvolvimento local
    }
    
    // Produção
    return 'https://seu-dominio.com/api/v1';
  }
}
*/

// ═════════════════════════════════════════════════════════════════════════════

// EXEMPLO 10: Tratamento de erro com retry
// ─────────────────────────────────────────────────────────────────────────
/*
Future<void> syncWithRetry(BuildContext context, {int maxRetries = 3}) async {
  final syncProvider = context.read<SyncProvider>();
  int attempts = 0;

  while (attempts < maxRetries) {
    try {
      await syncProvider.syncNow();
      return; // Sucesso!
    } catch (e) {
      attempts++;
      if (attempts >= maxRetries) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Falha na sincronização: $e'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      // Aguardar antes de tentar novamente
      await Future.delayed(const Duration(seconds: 2));
    }
  }
}
*/

// ═════════════════════════════════════════════════════════════════════════════
// RESUMO DE INTEGRAÇÃO
// ═════════════════════════════════════════════════════════════════════════════
/*
1. INICIALIZAR:
   - Criar SyncService(database: db)
   - Adicionar SyncProvider ao MultiProvider em main()

2. USAR EM WIDGETS:
   - Consumer<SyncProvider>() para acessar estado
   - context.read<SyncProvider>() para ações
   - SyncStatusWidget() para exibir status

3. REGISTRAR MUDANÇAS:
   - recordLocalChange() para CREATE/UPDATE/DELETE
   - Chamado automaticamente quando dados mudam

4. SINCRONIZAR:
   - syncNow() para sincronização manual
   - Auto-sync ativado quando servidor estiver pronto

5. INTEGRAR SERVIDOR:
   - Alterar URL em platform_config.dart
   - Verificar endpoints em BACKEND_SETUP.md
   - Testar sincronização

TODO: {SERVIDOR} 
Quando o servidor estiver pronto, procure por {SERVIDOR} no código
e siga as instruções para integração.
*/

// ═════════════════════════════════════════════════════════════════════════════
