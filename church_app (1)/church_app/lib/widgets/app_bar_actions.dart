// lib/widgets/app_bar_actions.dart
import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/content_provider.dart';
import '../router/app_router.dart';

/// AppBar padrão do app.
/// - Esquerda: botão Pix/doação (ícone de moeda)
/// - Direita: sino de notificação com badge + (se admin/líder) botão de gerenciar conteúdo
///
/// Use [showManageButton] para controlar se o botão de gerenciar aparece.
/// Use [onManageAdd] e [onManageRemove] para as ações.
class ChurchAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showManageButton;
  final VoidCallback? onManageAdd;
  final VoidCallback? onManageRemove;
  final List<Widget>? extraActions;
  final Widget? leading;
  final bool automaticallyImplyLeading;

  const ChurchAppBar({
    super.key,
    required this.title,
    this.showManageButton = false,
    this.onManageAdd,
    this.onManageRemove,
    this.extraActions,
    this.leading,
    this.automaticallyImplyLeading = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final canManage = auth.canManageContent;

    return AppBar(
      title: Text(title),
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading ?? _buildPixButton(context),
      leadingWidth: 56,
      actions: [
        // ── Sino de notificações ───────────────────────────────────────────
        _NotificationBellButton(),
        // ── Botão de gerenciar conteúdo (admin/líder) ─────────────────────
        if (showManageButton && canManage)
          _ManageContentButton(
            onAdd: onManageAdd,
            onRemove: onManageRemove,
          ),
        // ── Ações extras passadas pela tela ───────────────────────────────
        if (extraActions != null) ...extraActions!,
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildPixButton(BuildContext context) {
    return IconButton(
      tooltip: 'Doações via Pix',
      icon: const Icon(Icons.monetization_on_outlined),
      onPressed: () => context.push(AppRoutes.pix),
    );
  }
}

// ── Sino de notificações com badge ────────────────────────────────────────────

class _NotificationBellButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final notifProvider = context.watch<NotificationProvider>();
    final count = notifProvider.unreadCount;

    return badges.Badge(
      showBadge: count > 0,
      position: badges.BadgePosition.topEnd(top: 4, end: 4),
      badgeContent: Text(
        count > 99 ? '99+' : count.toString(),
        style: const TextStyle(color: Colors.white, fontSize: 9),
      ),
      badgeAnimation: const badges.BadgeAnimation.scale(
        animationDuration: Duration(milliseconds: 300),
      ),
      child: IconButton(
        tooltip: 'Notificações',
        icon: const Icon(Icons.notifications_outlined),
        onPressed: () => context.push(AppRoutes.notifications),
      ),
    );
  }
}

// ── Botão de gerenciar conteúdo ───────────────────────────────────────────────

class _ManageContentButton extends StatelessWidget {
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;

  const _ManageContentButton({this.onAdd, this.onRemove});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Gerenciar conteúdo',
      icon: const Icon(Icons.admin_panel_settings_outlined),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => [
        if (onAdd != null)
          PopupMenuItem<String>(
            value: 'add',
            onTap: onAdd,
            child: const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.add_circle_outline),
              title: Text('Adicionar'),
            ),
          ),
        if (onRemove != null)
          PopupMenuItem<String>(
            value: 'remove',
            onTap: onRemove,
            child: const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.remove_circle_outline, color: Colors.red),
              title: Text('Remover', style: TextStyle(color: Colors.red)),
            ),
          ),
      ],
    );
  }
}

// ── Diálogo de confirmação de exclusão ───────────────────────────────────────

Future<bool> showDeleteConfirmation(
  BuildContext context, {
  required String itemName,
  String? details,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Confirmar exclusão'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Deseja remover "$itemName"?'),
              if (details != null) ...[
                const SizedBox(height: 8),
                Text(details,
                    style: TextStyle(
                        color: Colors.grey.shade600, fontSize: 13)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Remover'),
            ),
          ],
        ),
      ) ??
      false;
}
