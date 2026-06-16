// lib/screens/members/members_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/enums.dart';
import '../../core/security.dart';
import '../../data/local/database.dart';
import '../../providers/auth_provider.dart';
import '../../providers/content_provider.dart';
import '../../widgets/app_bar_actions.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});
  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  bool _showRemoveMode = false;
  String _searchQuery = '';

  void _onRemove() => setState(() => _showRemoveMode = !_showRemoveMode);

  void _openDetail(User member, AuthProvider auth, MemberProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MemberDetailSheet(
        member: member,
        auth: auth,
        memberProvider: provider,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final memberProvider = context.watch<MemberProvider>();
    final allMembers = memberProvider.members;
    final filtered = _searchQuery.isEmpty
        ? allMembers
        : allMembers
            .where((m) =>
                m.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                m.email.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

    return Scaffold(
      appBar: ChurchAppBar(
        title: 'Membros',
        showManageButton: auth.canManageMembers,
        onManageRemove: auth.canManageMembers ? _onRemove : null,
      ),
      body: Column(
        children: [
          // ── Pesquisa ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Pesquisar membro...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          // ── Contagem ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${filtered.length} membro${filtered.length != 1 ? 's' : ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          // ── Lista ─────────────────────────────────────────────────────
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text('Nenhum membro encontrado.',
                        style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, i) => _MemberTile(
                      member: filtered[i],
                      currentUser: auth.currentUser,
                      showRemoveMode:
                          _showRemoveMode && auth.canManageMembers,
                      onRoleChanged: auth.canManageMembers
                          ? (role) async {
                              await memberProvider.updateMemberRole(
                                  filtered[i].id, role);
                            }
                          : null,
                      onTap: () =>
                          _openDetail(filtered[i], auth, memberProvider),
                      onRemove: auth.canManageMembers &&
                              filtered[i].id != auth.currentUser?.id
                          ? () async {
                              final cellProvider =
                                  context.read<MemberProvider>();
                              final confirm = await showDeleteConfirmation(
                                  context,
                                  itemName: filtered[i].name,
                                  details:
                                      'O membro será desativado e não poderá mais acessar o app.');
                              if (confirm && mounted) {
                                await cellProvider
                                    .deactivateMember(filtered[i].id);
                              }
                            }
                          : null,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TILE DA LISTA
// ─────────────────────────────────────────────────────────────────────────────

class _MemberTile extends StatelessWidget {
  final User member;
  final User? currentUser;
  final bool showRemoveMode;
  final void Function(String role)? onRoleChanged;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;

  const _MemberTile({
    required this.member,
    required this.currentUser,
    required this.showRemoveMode,
    this.onRoleChanged,
    this.onRemove,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final role = UserRole.fromString(member.role);
    final scheme = Theme.of(context).colorScheme;
    final isCurrentUser = currentUser?.id == member.id;

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundImage:
            member.photoUrl != null ? NetworkImage(member.photoUrl!) : null,
        child: member.photoUrl == null
            ? Text(member.name.substring(0, 1).toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.bold))
            : null,
      ),
      title: Row(
        children: [
          Text(member.name,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          if (isCurrentUser) ...[
            const SizedBox(width: 6),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('Você',
                  style: TextStyle(
                      color: scheme.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ],
      ),
      subtitle: Text(member.email,
          style: const TextStyle(fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onRoleChanged != null)
            DropdownButton<String>(
              value: member.role,
              underline: const SizedBox.shrink(),
              items: UserRole.values
                  .map<DropdownMenuItem<String>>((r) => DropdownMenuItem<String>(
                        value: r.name,
                        child: Text(r.label,
                            style: const TextStyle(fontSize: 13)),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) onRoleChanged!(v);
              },
            )
          else
            _RoleBadge(role: role),
          if (showRemoveMode && onRemove != null && !isCurrentUser)
            IconButton(
              icon: const Icon(Icons.person_remove_outlined,
                  color: Colors.red, size: 20),
              onPressed: onRemove,
            ),
          const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHEET DE DETALHES
// ─────────────────────────────────────────────────────────────────────────────

class _MemberDetailSheet extends StatefulWidget {
  final User member;
  final AuthProvider auth;
  final MemberProvider memberProvider;

  const _MemberDetailSheet({
    required this.member,
    required this.auth,
    required this.memberProvider,
  });

  @override
  State<_MemberDetailSheet> createState() => _MemberDetailSheetState();
}

class _MemberDetailSheetState extends State<_MemberDetailSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _addressCtrl;

  // Admin only
  late final TextEditingController _emailCtrl;
  late final TextEditingController _newPassCtrl;

  bool _saving = false;
  bool _isAdmin = false;
  bool _isLeaderOrAdmin = false;

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    _nameCtrl    = TextEditingController(text: m.name);
    _phoneCtrl   = TextEditingController(text: m.phone ?? '');
    _ageCtrl     = TextEditingController(text: m.age?.toString() ?? '');
    _addressCtrl = TextEditingController(text: m.address ?? '');
    _emailCtrl   = TextEditingController(text: m.email);
    _newPassCtrl = TextEditingController();

    _isAdmin = widget.auth.userRole == UserRole.admin;
    _isLeaderOrAdmin = widget.auth.userRole == UserRole.leader || _isAdmin;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    _addressCtrl.dispose();
    _emailCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final db = context.read<AppDatabase>();

    // Salva detalhes básicos (líder e admin)
    await db.userDao.updateMemberDetails(
      userId: widget.member.id,
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text.trim()),
      address:
          _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
    );

    // Admin: atualiza email
    if (_isAdmin && _emailCtrl.text.trim() != widget.member.email) {
      await db.userDao.updateUserEmail(
        userId: widget.member.id,
        email: _emailCtrl.text.trim().toLowerCase(),
      );
    }

    // Admin: atualiza senha se preenchida
    if (_isAdmin && _newPassCtrl.text.isNotEmpty) {
      final salt = SecurityUtils.generateSalt();
      final hash = SecurityUtils.hashPassword(_newPassCtrl.text, salt);
      await db.userDao.updateUserPassword(
        userId: widget.member.id,
        passwordHash: hash,
        passwordSalt: salt,
      );
    }

    // A lista de membros atualiza automaticamente via stream (watchAllActiveUsers)

    if (mounted) {
      setState(() => _saving = false);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dados salvos com sucesso!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final role = UserRole.fromString(widget.member.role);

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: ListView(
          controller: scrollCtrl,
          padding: EdgeInsets.fromLTRB(
              20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          children: [
            // ── Handle ──────────────────────────────────────────────────
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // ── Avatar + Nome + Cargo ────────────────────────────────────
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundImage: widget.member.photoUrl != null
                      ? NetworkImage(widget.member.photoUrl!)
                      : null,
                  child: widget.member.photoUrl == null
                      ? Text(
                          widget.member.name.substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold),
                        )
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.member.name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      _RoleBadge(role: role),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 8),

            // ── Campos editáveis (líder e admin) ─────────────────────────
            if (_isLeaderOrAdmin) ...[
              Text('Informações do membro',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: scheme.primary)),
              const SizedBox(height: 12),

              _Field(label: 'Nome completo', controller: _nameCtrl,
                  icon: Icons.person_outline),
              const SizedBox(height: 10),
              _Field(label: 'Celular', controller: _phoneCtrl,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 10),
              _Field(label: 'Idade', controller: _ageCtrl,
                  icon: Icons.cake_outlined,
                  keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              _Field(label: 'Endereço', controller: _addressCtrl,
                  icon: Icons.home_outlined, maxLines: 2),

              // ── Seção exclusiva do Admin ─────────────────────────────
              if (_isAdmin) ...[
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 8),
                Text('Acesso (somente admin)',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.red.shade700)),
                const SizedBox(height: 12),
                _Field(label: 'E-mail', controller: _emailCtrl,
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 10),
                _Field(
                    label: 'Nova senha (deixe vazio para não alterar)',
                    controller: _newPassCtrl,
                    icon: Icons.lock_outline,
                    obscureText: true),
              ],

              const SizedBox(height: 24),

              // ── Botão Salvar ─────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.save_outlined),
                  label: Text(_saving ? 'Salvando...' : 'Salvar alterações'),
                ),
              ),
            ] else ...[
              // ── Visualização somente leitura (não deve chegar aqui) ───
              _InfoRow(icon: Icons.email_outlined, label: 'E-mail',
                  value: widget.member.email),
              if (widget.member.phone != null)
                _InfoRow(icon: Icons.phone_outlined, label: 'Celular',
                    value: widget.member.phone!),
              if (widget.member.age != null)
                _InfoRow(icon: Icons.cake_outlined, label: 'Idade',
                    value: '${widget.member.age} anos'),
              if (widget.member.address != null)
                _InfoRow(icon: Icons.home_outlined, label: 'Endereço',
                    value: widget.member.address!),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WIDGETS AUXILIARES
// ─────────────────────────────────────────────────────────────────────────────

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int maxLines;

  const _Field({
    required this.label,
    required this.controller,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: const OutlineInputBorder(),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final UserRole role;
  const _RoleBadge({required this.role});

  Color _color() {
    switch (role) {
      case UserRole.admin:
        return Colors.red.shade700;
      case UserRole.leader:
        return Colors.orange.shade700;
      case UserRole.member:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        role.label,
        style: TextStyle(
            color: _color(), fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
