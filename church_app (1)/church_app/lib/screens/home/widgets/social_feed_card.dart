// lib/screens/home/widgets/social_feed_card.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants.dart';
import '../../../core/enums.dart';

/// Card de rede social que abre o link externo ou a live do YouTube
class SocialFeedCard extends StatelessWidget {
  final SocialProfile profile;

  const SocialFeedCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _platformStyle(profile.platform);

    return GestureDetector(
      onTap: () => _open(context),
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              profile.platform.label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              profile.displayName,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    profile.platform == SocialPlatform.youtube
                        ? Icons.play_arrow
                        : Icons.open_in_new,
                    color: Colors.white,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    profile.platform == SocialPlatform.youtube
                        ? 'Ver Live'
                        : 'Acessar',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final url = profile.profileUrl;
    if (url == null) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível abrir o link.')),
        );
      }
    }
  }

  (Color, IconData) _platformStyle(SocialPlatform platform) {
    switch (platform) {
      case SocialPlatform.youtube:
        return (const Color(0xFFFF0000), Icons.smart_display_outlined);
      case SocialPlatform.facebook:
        return (const Color(0xFF1877F2), Icons.facebook);
      case SocialPlatform.instagram:
        return (const Color(0xFFE1306C), Icons.camera_alt_outlined);
    }
  }
}
