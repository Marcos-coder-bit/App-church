// lib/screens/calendar/widgets/event_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../data/local/database.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final bool showRemove;
  final VoidCallback? onRemove;

  const EventCard({
    super.key,
    required this.event,
    this.showRemove = false,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isUpcoming =
        event.eventDate.isAfter(DateTime.now().subtract(const Duration(hours: 1)));

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Data visual ─────────────────────────────────────────────
              Container(
                width: 56,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isUpcoming
                      ? scheme.primary
                      : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      DateFormat('dd').format(event.eventDate),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold),
                    ),
                    Text(
                      DateFormat('MMM', 'pt_BR')
                          .format(event.eventDate)
                          .toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 11),
                    ),
                    Text(
                      DateFormat('yyyy').format(event.eventDate),
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // ── Info ────────────────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    if (event.description != null &&
                        event.description!.isNotEmpty)
                      Text(
                        event.description!,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time,
                            size: 14,
                            color: scheme.primary),
                        const SizedBox(width: 4),
                        Text(event.eventTime,
                            style: TextStyle(
                                fontSize: 12, color: scheme.primary)),
                        if (event.location != null) ...[
                          const SizedBox(width: 12),
                          Icon(Icons.place_outlined,
                              size: 14,
                              color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              event.location!,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // ── Remover ──────────────────────────────────────────────────
              if (showRemove)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: onRemove,
                  iconSize: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _EventDetailSheet(event: event),
    );
  }
}

class _EventDetailSheet extends StatelessWidget {
  final Event event;
  const _EventDetailSheet({required this.event});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (_, scrollController) => SingleChildScrollView(
        controller: scrollController,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Handle ───────────────────────────────────────────────────
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              if (event.imageUrl != null && event.imageUrl!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    event.imageUrl!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              if (event.imageUrl != null) const SizedBox(height: 16),
              Text(event.title,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'Data',
                value: DateFormat('EEEE, d \'de\' MMMM \'de\' yyyy', 'pt_BR')
                    .format(event.eventDate),
                color: scheme.primary,
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.access_time_outlined,
                label: 'Horário',
                value: event.eventTime,
                color: scheme.primary,
              ),
              if (event.location != null) ...[
                const SizedBox(height: 12),
                _InfoRow(
                  icon: Icons.place_outlined,
                  label: 'Local',
                  value: event.location!,
                  color: scheme.primary,
                ),
              ],
              if (event.description != null &&
                  event.description!.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 12),
                Text('Sobre o evento',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(event.description!,
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
              // NOTA: Sistema de tickets reservado para versão futura.
              // Quando implementado, adicionar botão aqui para compra de ingressos.
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      color: Colors.grey.shade600, fontSize: 12)),
              const SizedBox(height: 2),
              Text(value,
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
