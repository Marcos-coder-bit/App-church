import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants.dart';

class PixScreen extends StatefulWidget {
  const PixScreen({super.key});
  @override
  State<PixScreen> createState() => _PixScreenState();
}

class _PixScreenState extends State<PixScreen> {
  final _amountCtrl = TextEditingController();
  String? _pixPayload;

  get additionalData6304 => null;

  @override
  void initState() {
    super.initState();
    // Gera payload sem valor fixo ao abrir a tela
    _pixPayload = _buildPixPayload(null);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  // ── Geração do payload EMV Pix (padrão Banco Central) ────────────────────
  String _buildPixPayload(double? amount) {
    String format(String id, String value) {
      final len = value.length.toString().padLeft(2, '0');
      return '$id$len$value';
    }

    final gui = format('00', 'BR.GOV.BCB.PIX');
    final key = format('01', AppConstants.pixKey);
    final merchantInfo = format('26', '$gui$key');

    final amountStr =
        amount != null ? format('54', amount.toStringAsFixed(2)) : '';

    // Transaction Currency BRL (ID 53)
    const currency = '5303986';

    // Country Code (ID 58)
    const country = '5802BR';

    // Merchant Name (ID 59)
    final name = format(
        '59',
        AppConstants.pixReceiverName
            .substring(0, 25.clamp(0, AppConstants.pixReceiverName.length)));

    // Merchant City (ID 60)
    final city = format(
        '60',
        AppConstants.pixCity
            .substring(0, 15.clamp(0, AppConstants.pixCity.length)));

    // Additional Data (ID 62) — txid
    final txid = format('05', '***');
    final additionalData = format('62', txid);

    // Monta o payload sem o CRC
    final payload =
        '000201$merchantInfo$currency$country$name$city$amountStr${additionalData}6304';

    // Calcula CRC16-CCITT
    final crc = _crc16(payload);
    return '$payload${crc.toRadixString(16).toUpperCase().padLeft(4, '0')}';
  }

  int _crc16(String payload) {
    final bytes = utf8.encode(payload);
    int crc = 0xFFFF;
    for (final byte in bytes) {
      crc ^= (byte << 8);
      for (int j = 0; j < 8; j++) {
        if ((crc & 0x8000) != 0) {
          crc = (crc << 1) ^ 0x1021;
        } else {
          crc = crc << 1;
        }
        crc &= 0xFFFF;
      }
    }
    return crc;
  }

  void _generateWithAmount() {
    final raw = _amountCtrl.text.trim().replaceAll(',', '.');
    final amount = double.tryParse(raw);
    setState(() {
      _pixPayload = _buildPixPayload(amount);
    });
  }

  void _copyCode() {
    if (_pixPayload == null) return;
    Clipboard.setData(ClipboardData(text: _pixPayload!));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Código Pix copiado!'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Doações — Pix')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Header ────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    scheme.primary,
                    scheme.primary.withValues(alpha: 0.7)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(Icons.volunteer_activism,
                      color: Colors.white, size: 48),
                  const SizedBox(height: 12),
                  const Text(
                    'Contribua com a Igreja',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '"Cada um dê conforme determinou em seu coração,\nnão com pesar ou por obrigação."\n— 2 Coríntios 9:7',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                        fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── Valor opcional ────────────────────────────────────────────
            Text('Valor (opcional)',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'R\$ 0,00',
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    onChanged: (_) => _generateWithAmount(),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _generateWithAmount,
                  style:
                      ElevatedButton.styleFrom(minimumSize: const Size(60, 52)),
                  child: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // ── QR Code ───────────────────────────────────────────────────
            if (_pixPayload != null)
              Column(
                children: [
                  Text('Escaneie o QR Code',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4)),
                      ],
                    ),
                    child: QrImageView(
                      data: _pixPayload!,
                      version: QrVersions.auto,
                      size: 200,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Info do recebedor ─────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: scheme.primary.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _InfoRow(
                            icon: Icons.person_outline,
                            label: 'Recebedor',
                            value: AppConstants.pixReceiverName),
                        const SizedBox(height: 8),
                        const _InfoRow(
                            icon: Icons.key_outlined,
                            label: 'Chave Pix',
                            value: AppConstants.pixKey),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Copiar código ─────────────────────────────────────
                  OutlinedButton.icon(
                    onPressed: _copyCode,
                    icon: const Icon(Icons.copy_outlined),
                    label: const Text('Copiar código Pix'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 32),
            Text(
              'Obrigado pela sua contribuição!\nSua semente faz a diferença.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.grey.shade500, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text('$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        Expanded(
          child: Text(value,
              style: const TextStyle(fontSize: 13),
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
