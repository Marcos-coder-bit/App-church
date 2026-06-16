// lib/screens/maps/widgets/cell_side_panel.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/local/database.dart';

class CellSidePanel extends StatelessWidget {
  final List<Cell> cells;
  final Cell? selectedCell;
  final bool showRemoveMode;
  final void Function(Cell) onCellTap;
  final void Function(Cell) onCellRemove;

  const CellSidePanel({
    super.key,
    required this.cells,
    required this.selectedCell,
    required this.showRemoveMode,
    required this.onCellTap,
    required this.onCellRemove,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, -4)),
        ],
      ),
      child: Column(
        children: [
          // ── Handle ───────────────────────────────────────────────────────
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 4),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.home_work_outlined,
                    color: scheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Células (${cells.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (showRemoveMode) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text('Modo remoção',
                        style: TextStyle(
                            color: Colors.red,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          // ── Lista de células ──────────────────────────────────────────────
          Expanded(
            child: cells.isEmpty
                ? const Center(
                    child: Text('Nenhuma célula cadastrada.',
                        style: TextStyle(color: Colors.grey)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: cells.length,
                    itemBuilder: (context, i) {
                      final cell = cells[i];
                      final isSelected = selectedCell?.id == cell.id;
                      return InkWell(
                        onTap: () => onCellTap(cell),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          color: isSelected
                              ? scheme.primary.withValues(alpha: 0.08)
                              : null,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? scheme.primary
                                      : scheme.primary.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.home_work,
                                  color: isSelected
                                      ? Colors.white
                                      : scheme.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(cell.name,
                                        style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: isSelected
                                                ? scheme.primary
                                                : null)),
                                    if (cell.leaderName != null)
                                      Text('Líder: ${cell.leaderName}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall),
                                    if (cell.schedule != null)
                                      Text(cell.schedule!,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall),
                                    if (cell.address != null)
                                      Text(
                                        cell.address!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                              ),
                              // ── Ações ─────────────────────────────────
                              Column(
                                children: [
                                  if (cell.leaderPhone != null)
                                    IconButton(
                                      icon: const Icon(Icons.phone_outlined,
                                          size: 18),
                                      tooltip: 'Ligar',
                                      onPressed: () async {
                                        final uri = Uri.parse(
                                            'tel:${cell.leaderPhone}');
                                        if (await canLaunchUrl(uri)) {
                                          launchUrl(uri);
                                        }
                                      },
                                    ),
                                  if (showRemoveMode)
                                    IconButton(
                                      icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                          size: 18),
                                      tooltip: 'Remover',
                                      onPressed: () => onCellRemove(cell),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
