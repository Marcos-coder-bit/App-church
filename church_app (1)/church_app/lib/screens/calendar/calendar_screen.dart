// lib/screens/calendar/calendar_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/local/database.dart';
import '../../providers/auth_provider.dart';
import '../../providers/content_provider.dart';
import '../../widgets/app_bar_actions.dart';
import 'dialogs/add_event_dialog.dart';
import 'widgets/event_card.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _showRemoveMode = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onAdd() {
    showDialog(context: context, builder: (_) => const AddEventDialog());
  }

  void _onRemove() {
    setState(() => _showRemoveMode = !_showRemoveMode);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final events = context.watch<EventProvider>().events;
    final now = DateTime.now().subtract(const Duration(hours: 1));
    final upcoming =
        events.where((e) => e.eventDate.isAfter(now)).toList()
          ..sort((a, b) => a.eventDate.compareTo(b.eventDate));
    final past =
        events.where((e) => e.eventDate.isBefore(now)).toList()
          ..sort((a, b) => b.eventDate.compareTo(a.eventDate));

    return Scaffold(
      appBar: ChurchAppBar(
        title: 'Agenda',
        showManageButton: auth.canManageContent,
        onManageAdd: _onAdd,
        onManageRemove: _onRemove,
        extraActions: [
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: const [
              Tab(text: 'Próximos'),
              Tab(text: 'Anteriores'),
            ],
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _EventList(
            events: upcoming,
            emptyMessage: 'Nenhum evento próximo.',
            showRemoveMode: _showRemoveMode && auth.canManageContent,
          ),
          _EventList(
            events: past,
            emptyMessage: 'Nenhum evento anterior.',
            showRemoveMode: _showRemoveMode && auth.canManageContent,
          ),
        ],
      ),
    );
  }
}

class _EventList extends StatelessWidget {
  final List<Event> events;
  final String emptyMessage;
  final bool showRemoveMode;

  const _EventList({
    required this.events,
    required this.emptyMessage,
    required this.showRemoveMode,
  });

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(emptyMessage,
                style:
                    TextStyle(color: Colors.grey.shade500, fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: events.length,
      itemBuilder: (context, i) => EventCard(
        event: events[i],
        showRemove: showRemoveMode,
        onRemove: () async {
          final confirm = await showDeleteConfirmation(
            context,
            itemName: events[i].title,
          );
          if (confirm && context.mounted) {
            context.read<EventProvider>().deleteEvent(events[i].id);
          }
        },
      ),
    );
  }
}
