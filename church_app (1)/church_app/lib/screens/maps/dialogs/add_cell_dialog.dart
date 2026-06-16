// lib/screens/maps/dialogs/add_cell_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../core/constants.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/content_provider.dart';
import '../../../services/location_service.dart';

class AddCellDialog extends StatefulWidget {
  final LatLng initialPosition;
  const AddCellDialog({super.key, required this.initialPosition});
  @override
  State<AddCellDialog> createState() => _AddCellDialogState();
}

class _AddCellDialogState extends State<AddCellDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _leaderCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _scheduleCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final MapController _mapCtrl = MapController();
  late LatLng _selectedPosition;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _selectedPosition = widget.initialPosition;
    _reverseGeocode();
  }

  Future<void> _reverseGeocode() async {
    final address =
        await LocationService.reverseGeocode(_selectedPosition);
    if (address != null && mounted) {
      setState(() => _addressCtrl.text = address.split(',').take(3).join(', '));
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _leaderCtrl.dispose();
    _phoneCtrl.dispose();
    _scheduleCtrl.dispose();
    _addressCtrl.dispose();
    _mapCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final provider = context.read<CellProvider>();
    final ok = await provider.addCell(
      name: _nameCtrl.text.trim(),
      description:
          _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      latitude: _selectedPosition.latitude,
      longitude: _selectedPosition.longitude,
      address:
          _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      leaderName:
          _leaderCtrl.text.trim().isEmpty ? null : _leaderCtrl.text.trim(),
      leaderPhone:
          _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      schedule: _scheduleCtrl.text.trim().isEmpty
          ? null
          : _scheduleCtrl.text.trim(),
      createdBy: auth.currentUser!.id,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 680),
        child: Column(
          children: [
            // ── Título ────────────────────────────────────────────────────
            AppBar(
              title: const Text('Nova Célula'),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context))
              ],
            ),
            // ── Mapa para escolher posição ────────────────────────────────
            SizedBox(
              height: 180,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapCtrl,
                    options: MapOptions(
                      initialCenter: _selectedPosition,
                      initialZoom: 15,
                      onTap: (_, latLng) async {
                        setState(() => _selectedPosition = latLng);
                        final addr =
                            await LocationService.reverseGeocode(latLng);
                        if (addr != null && mounted) {
                          setState(() => _addressCtrl.text =
                              addr.split(',').take(3).join(', '));
                        }
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: AppConstants.osmTileUrl,
                        userAgentPackageName: AppConstants.packageName,
                      ),
                      MarkerLayer(markers: [
                        Marker(
                          point: _selectedPosition,
                          child: const Icon(Icons.location_on,
                              color: Colors.red, size: 40),
                        )
                      ]),
                    ],
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Toque no mapa para posicionar',
                        style: TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ── Formulário ────────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Nome da célula *'),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Informe o nome' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _addressCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Endereço'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _leaderCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Nome do líder'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration:
                            const InputDecoration(labelText: 'Telefone do líder'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _scheduleCtrl,
                        decoration: const InputDecoration(
                            labelText: 'Horário (ex: Toda sexta às 19h30)'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                            labelText: 'Descrição (opcional)'),
                      ),
                      const SizedBox(height: 20),
                      _loading
                          ? const CircularProgressIndicator()
                          : ElevatedButton(
                              onPressed: _submit,
                              child: const Text('Salvar célula'),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
