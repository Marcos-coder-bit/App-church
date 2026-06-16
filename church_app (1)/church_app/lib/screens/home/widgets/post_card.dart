// lib/screens/home/widgets/post_card.dart
import 'package:flutter/material.dart';
import '../../../core/enums.dart';
import '../../../data/local/database.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final bool showRemove;
  final VoidCallback? onRemove;

  const PostCard({
    super.key,
    required this.post,
    this.showRemove = false,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final type = PostType.fromString(post.postType);
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Imagem (se houver) ────────────────────────────────────────
          if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(
                post.imageUrl!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Tags ─────────────────────────────────────────────────
                Row(
                  children: [
                    if (post.isPinned)
                      _Tag(
                          label: 'Fixado',
                          icon: Icons.push_pin,
                          color: scheme.primary),
                    if (post.isPinned) const SizedBox(width: 8),
                    _Tag(label: type.label, color: Colors.grey.shade600),
                  ],
                ),
                const SizedBox(height: 8),
                // ── Título ────────────────────────────────────────────────
                Text(post.title,
                    style: Theme.of(context).textTheme.titleMedium),
                if (post.content.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    post.content,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                // ── Footer ────────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDate(post.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (showRemove)
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        onPressed: onRemove,
                        tooltip: 'Remover publicação',
                        iconSize: 20,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}';
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const _Tag({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
