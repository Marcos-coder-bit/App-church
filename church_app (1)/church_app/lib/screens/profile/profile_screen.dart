// lib/screens/profile/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/enums.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../router/app_router.dart';
import '../../widgets/app_bar_actions.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return const SizedBox.shrink();

    final role = UserRole.fromString(user.role);

    return Scaffold(
      appBar: const ChurchAppBar(title: 'Perfil'),
      body: ListView(
        children: [
          // ── Header do perfil ──────────────────────────────────────────
          _ProfileHeader(
            name: user.name,
            email: user.email,
            photoUrl: user.photoUrl,
            role: role,
          ),
          const Divider(height: 1),

          // ── Seção: Configurações Visuais ──────────────────────────────
          const _SectionTitle(title: 'Configurações Visuais'),
          const _ThemeSettingTile(),
          const _FontScaleTile(),

          const Divider(height: 1),

          // ── Seção: Conta ──────────────────────────────────────────────
          const _SectionTitle(title: 'Conta'),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Alterar foto'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _changePhoto(context, auth),
          ),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text('Alterar e-mail'),
            subtitle: Text(user.email,
                style: const TextStyle(fontSize: 12)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showChangeEmailDialog(context),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Alterar senha'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showChangePasswordDialog(context),
          ),
          ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: const Text('Cargo'),
            trailing: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color:
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                role.label,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12),
              ),
            ),
          ),

          const Divider(height: 1),

          // ── Seção: Acessibilidade ─────────────────────────────────────
          const _SectionTitle(title: 'Acessibilidade'),
          const _HighContrastTile(),
          const _ReduceMotionTile(),

          const Divider(height: 1),

          // ── Logout ────────────────────────────────────────────────────
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Sair da conta',
                  style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _confirmLogout(context, auth),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _changePhoto(BuildContext context, AuthProvider auth) async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Câmera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Galeria'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            if (auth.currentUser?.photoUrl != null)
              ListTile(
                leading:
                    const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Remover foto',
                    style: TextStyle(color: Colors.red)),
                onTap: () => Navigator.pop(context, null),
              ),
          ],
        ),
      ),
    );

    if (source == null) {
      // Remover foto
      if (auth.currentUser?.photoUrl != null) {
        await auth.updatePhoto(null);
      }
      return;
    }

    final XFile? image = await picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 80,
    );

    if (image != null) {
      // TODO: fazer upload para storage e obter URL pública
      // Por ora salva o path local (funcional para exibição local)
      await auth.updatePhoto(image.path);
    }
  }

  Future<void> _showChangeEmailDialog(BuildContext context) async {
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool loading = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Alterar e-mail'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                      labelText: 'Novo e-mail'),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Informe o e-mail';
                    if (!v.contains('@')) return 'E-mail inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Senha atual'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Informe a senha' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      setS(() => loading = true);
                      final auth = context.read<AuthProvider>();
                      final error = await auth.changeEmail(
                        newEmail: emailCtrl.text.trim(),
                        currentPassword: passCtrl.text,
                      );
                      setS(() => loading = false);
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      if (error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error)),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('E-mail alterado com sucesso!')),
                        );
                      }
                    },
                    child: const Text('Salvar'),
                  ),
          ],
        ),
      ),
    );

    emailCtrl.dispose();
    passCtrl.dispose();
  }

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool loading = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Alterar senha'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: currentCtrl,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Senha atual'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Informe a senha atual' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: newCtrl,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Nova senha'),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Informe a nova senha';
                    if (v.length < 6) return 'Mínimo de 6 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Confirmar nova senha'),
                  validator: (v) {
                    if (v != newCtrl.text) return 'As senhas não coincidem';
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      setS(() => loading = true);
                      final auth = context.read<AuthProvider>();
                      final error = await auth.changePassword(
                        currentPassword: currentCtrl.text,
                        newPassword: newCtrl.text,
                      );
                      setS(() => loading = false);
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      if (error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error)),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Senha alterada com sucesso!')),
                        );
                      }
                    },
                    child: const Text('Salvar'),
                  ),
          ],
        ),
      ),
    );

    currentCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
  }

  Future<void> _confirmLogout(BuildContext context, AuthProvider auth) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sair da conta'),
        content: const Text('Deseja realmente sair?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await auth.logout();
      if (context.mounted) context.go(AppRoutes.login);
    }
  }
}

// ── Header do perfil ──────────────────────────────────────────────────────────

class _ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final String? photoUrl;
  final UserRole role;

  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.primary.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          // ── Foto ───────────────────────────────────────────────────────
          CircleAvatar(
            radius: 48,
            backgroundImage:
                photoUrl != null ? NetworkImage(photoUrl!) : null,
            backgroundColor: Colors.white.withValues(alpha: 0.3),
            child: photoUrl == null
                ? Text(
                    name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold),
                  )
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(email,
              style:
                  TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14)),
          const SizedBox(height: 12),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              role.label,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Tile de tema ──────────────────────────────────────────────────────────────

class _ThemeSettingTile extends StatelessWidget {
  const _ThemeSettingTile();

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return ListTile(
      leading: const Icon(Icons.dark_mode_outlined),
      title: const Text('Tema'),
      subtitle: Text(themeProvider.themeModeLabel),
      trailing: DropdownButton<AppThemeMode>(
        value: themeProvider.themeMode,
        underline: const SizedBox.shrink(),
        items: AppThemeMode.values.map((m) {
          String label;
          switch (m) {
            case AppThemeMode.light:
              label = 'Claro';
              break;
            case AppThemeMode.dark:
              label = 'Escuro';
              break;
            case AppThemeMode.system:
              label = 'Sistema';
              break;
          }
          return DropdownMenuItem(value: m, child: Text(label));
        }).toList(),
        onChanged: (m) {
          if (m != null) themeProvider.setThemeMode(m);
        },
      ),
    );
  }
}

// ── Tile de tamanho de fonte ──────────────────────────────────────────────────

class _FontScaleTile extends StatelessWidget {
  const _FontScaleTile();

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return ListTile(
      leading: const Icon(Icons.text_fields),
      title: const Text('Tamanho do texto'),
      subtitle: Text(themeProvider.fontScaleLabel),
      trailing: SizedBox(
        width: 180,
        child: Slider(
          value: themeProvider.fontScale,
          min: 0.8,
          max: 1.6,
          divisions: 4,
          label: themeProvider.fontScaleLabel,
          onChanged: (v) => themeProvider.setFontScale(v),
        ),
      ),
    );
  }
}

// ── Tile de alto contraste ────────────────────────────────────────────────────

class _HighContrastTile extends StatelessWidget {
  const _HighContrastTile();

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return SwitchListTile(
      secondary: const Icon(Icons.contrast),
      title: const Text('Alto contraste'),
      subtitle: const Text('Aumenta o contraste visual'),
      value: themeProvider.highContrast,
      onChanged: (v) => themeProvider.setHighContrast(v),
    );
  }
}

// ── Tile de reduzir animações ─────────────────────────────────────────────────

class _ReduceMotionTile extends StatelessWidget {
  const _ReduceMotionTile();

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return SwitchListTile(
      secondary: const Icon(Icons.animation),
      title: const Text('Reduzir animações'),
      subtitle: const Text('Para pessoas sensíveis a movimento'),
      value: themeProvider.reduceMotion,
      onChanged: (v) => themeProvider.setReduceMotion(v),
    );
  }
}

// ── Título de seção ───────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
          fontSize: 13,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
