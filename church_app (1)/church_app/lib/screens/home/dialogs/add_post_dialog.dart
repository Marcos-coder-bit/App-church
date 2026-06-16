// lib/screens/home/dialogs/add_post_dialog.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/enums.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/content_provider.dart';

class AddPostDialog extends StatefulWidget {
  const AddPostDialog({super.key});
  @override
  State<AddPostDialog> createState() => _AddPostDialogState();
}

class _AddPostDialogState extends State<AddPostDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();
  PostType _type = PostType.general;
  bool _pinned = false;
  bool _loading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final provider = context.read<PostProvider>();
    final ok = await provider.addPost(
      title: _titleCtrl.text.trim(),
      content: _contentCtrl.text.trim(),
      postType: _type.name,
      isPinned: _pinned,
      createdBy: auth.currentUser!.id,
      imageUrl:
          _imageCtrl.text.trim().isEmpty ? null : _imageCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova publicação'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Título *'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Informe o título' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contentCtrl,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Conteúdo *'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Informe o conteúdo' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<PostType>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Tipo'),
                items: PostType.values
                    .map<DropdownMenuItem<PostType>>((t) => DropdownMenuItem<PostType>(
                        value: t, child: Text(t.label)))
                    .toList(),
                onChanged: (v) => setState(() => _type = v!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _imageCtrl,
                decoration: const InputDecoration(
                    labelText: 'URL da imagem (opcional)'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Fixar publicação'),
                value: _pinned,
                onChanged: (v) => setState(() => _pinned = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar')),
        _loading
            ? const CircularProgressIndicator()
            : ElevatedButton(
                onPressed: _submit,
                child: const Text('Publicar'),
              ),
      ],
    );
  }
}
