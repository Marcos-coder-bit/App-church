// lib/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/content_provider.dart';
import '../../widgets/app_bar_actions.dart';
import 'dialogs/add_post_dialog.dart';
import 'dialogs/add_worship_dialog.dart';
import 'widgets/post_card.dart';
import 'widgets/worship_schedule_banner.dart';
import 'widgets/social_feed_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showRemoveMode = false;

  void _onAdd(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AddOptionsSheet(
        onAddPost: () {
          Navigator.pop(context);
          showDialog(context: context, builder: (_) => const AddPostDialog());
        },
        onAddWorshipSchedule: () {
          Navigator.pop(context);
          showDialog(
              context: context,
              builder: (_) => const AddWorshipScheduleDialog());
        },
      ),
    );
  }

  void _onRemove() {
    setState(() => _showRemoveMode = !_showRemoveMode);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final postProvider = context.watch<PostProvider>();

    return Scaffold(
      appBar: ChurchAppBar(
        title: 'Igreja',
        showManageButton: auth.canManageContent,
        onManageAdd: () => _onAdd(context),
        onManageRemove: _onRemove,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            // ── Banner de horários dos cultos (sempre fixo no topo) ───────
            const WorshipScheduleBanner(),

            // ── Posts fixados ─────────────────────────────────────────────
            if (postProvider.pinnedPosts.isNotEmpty) ...[
              _SectionHeader(
                title: 'Fixados',
                icon: Icons.push_pin,
                removeMode: _showRemoveMode,
              ),
              ...postProvider.pinnedPosts.map((post) => PostCard(
                    post: post,
                    showRemove: _showRemoveMode && auth.canManageContent,
                    onRemove: () async {
                      final confirm = await showDeleteConfirmation(context,
                          itemName: post.title);
                      if (confirm && mounted) {
                        context.read<PostProvider>().deletePost(post.id);
                      }
                    },
                  )),
            ],

            // ── Feeds de redes sociais ────────────────────────────────────
            const _SectionHeader(
              title: 'Redes Sociais',
              icon: Icons.rss_feed,
              removeMode: false,
            ),
            SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                itemCount: AppConstants.socialProfiles.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) =>
                    SocialFeedCard(profile: AppConstants.socialProfiles[i]),
              ),
            ),

            // ── Posts gerais ──────────────────────────────────────────────
            _SectionHeader(
              title: 'Publicações',
              icon: Icons.article_outlined,
              removeMode: _showRemoveMode,
            ),
            if (postProvider.regularPosts.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text('Nenhuma publicação ainda.',
                      style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              ...postProvider.regularPosts.map((post) => PostCard(
                    post: post,
                    showRemove: _showRemoveMode && auth.canManageContent,
                    onRemove: () async {
                      final confirm = await showDeleteConfirmation(context,
                          itemName: post.title);
                      if (confirm && mounted) {
                        context.read<PostProvider>().deletePost(post.id);
                      }
                    },
                  )),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool removeMode;

  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.removeMode,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          if (removeMode) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
    );
  }
}

class _AddOptionsSheet extends StatelessWidget {
  final VoidCallback onAddPost;
  final VoidCallback onAddWorshipSchedule;

  const _AddOptionsSheet({
    required this.onAddPost,
    required this.onAddWorshipSchedule,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('O que deseja adicionar?',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: const Text('Nova publicação'),
            onTap: onAddPost,
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Horário de culto'),
            onTap: onAddWorshipSchedule,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
