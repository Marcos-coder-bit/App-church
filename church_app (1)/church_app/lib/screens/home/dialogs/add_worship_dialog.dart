// lib/screens/home/dialogs/add_worship_dialog.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/enums.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/content_provider.dart';

class AddWorshipScheduleDialog extends StatefulWidget {
  const AddWorshipScheduleDialog({super.key});
  @override
  State<AddWorshipScheduleDialog> createState() =>
      _AddWorshipScheduleDialogState();
}

class _AddWorshipScheduleDialogState
    extends State<AddWorshipScheduleDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  int _dayIndex = 0;
  TimeOfDay _time = const TimeOfDay(hour: 19, minute: 0);
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final provider = context.read<WorshipScheduleProvider>();
    final timeStr =
        '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
    final ok = await provider.addSchedule(
      dayIndex: _dayIndex,
      time: timeStr,
      name: _nameCtrl.text.trim(),
      createdBy: auth.currentUser!.id,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Adicionar horário de culto'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                  labelText: 'Nome do culto *'),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _dayIndex,
              decoration: const InputDecoration(labelText: 'Dia da semana'),
              items: List.generate(
                7,
                (i) => DropdownMenuItem<int>(
                  value: i,
                  child: Text(DayOfWeek.fromIndex(i).label),
                ),
              ),
              onChanged: (v) => setState(() => _dayIndex = v!),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Horário'),
              trailing: TextButton.icon(
                icon: const Icon(Icons.access_time),
                label: Text(
                    '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}'),
                onPressed: _pickTime,
              ),
            ),
          ],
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
                child: const Text('Salvar'),
              ),
      ],
    );
  }
}
