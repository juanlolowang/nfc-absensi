import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/api_service.dart';

// NFC hanya tersedia di Android/iOS — di platform lain pakai mode manual
const bool _kIsNfcPlatform = bool.fromEnvironment('dart.library.io',
    defaultValue: false); // false di web

class ScanNFCScreen extends StatefulWidget {
  final JadwalModel jadwal;
  const ScanNFCScreen({super.key, required this.jadwal});

  @override
  State<ScanNFCScreen> createState() => _ScanNFCScreenState();
}

class _ScanNFCScreenState extends State<ScanNFCScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  bool _done = false;
  bool _success = false;
  String? _resultMessage;
  String _statusText = '';

  // Mode manual (untuk testing tanpa NFC hardware)
  final _manualUidCtrl = TextEditingController(text: '04:AB:CD:EF:12:34');
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _pulseAnim = Tween(begin: 0.9, end: 1.1).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));
    _statusText = 'Masukkan UID NFC untuk simulasi absensi';
  }

  Future<void> _submitAbsen(String uid) async {
    setState(() => _isLoading = true);
    final auth = context.read<AuthService>();
    final api = ApiService(baseUrl: auth.baseUrl, token: auth.token!);
    try {
      final res = await api.submitAbsen(nfcUid: uid);
      setState(() {
        _done = true;
        _success = true;
        _resultMessage = res['message'] ?? 'Absensi berhasil!';
        _statusText = 'Status: ${res['status'] ?? 'hadir'}';
        _isLoading = false;
      });
      _pulseController.stop();
    } catch (e) {
      setState(() {
        _done = true;
        _success = false;
        _resultMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
      _pulseController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _manualUidCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1B2A),
        elevation: 0,
        title: const Text('Scan NFC', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Info Jadwal
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.07),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.jadwal.mataKuliah,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.jadwal.jamMulai} – ${widget.jadwal.jamSelesai} | ${widget.jadwal.ruangan}',
                    style: TextStyle(color: Colors.blue.shade300, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // NFC Icon (animated)
            AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, __) => Transform.scale(
                scale: _done ? 1.0 : _pulseAnim.value,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: _done
                          ? (_success
                              ? [Colors.green.shade400, Colors.green.shade900]
                              : [Colors.red.shade400, Colors.red.shade900])
                          : [Colors.blue.shade400, Colors.blue.shade900],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_done
                                ? (_success ? Colors.green : Colors.red)
                                : Colors.blue)
                            .withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: Icon(
                    _done
                        ? (_success ? Icons.check_circle : Icons.error)
                        : Icons.nfc,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
            Text(
              _done ? (_resultMessage ?? '') : _statusText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _done
                    ? (_success ? Colors.green.shade300 : Colors.red.shade300)
                    : Colors.white70,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 32),

            // ─── Mode Manual (Testing) ─────────────────────────────────────
            if (!_done) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.bug_report,
                            size: 16, color: Colors.amber.shade300),
                        const SizedBox(width: 6),
                        Text('Mode Testing (tanpa NFC hardware)',
                            style: TextStyle(
                                color: Colors.amber.shade300,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _manualUidCtrl,
                      style: const TextStyle(
                          color: Colors.white, fontFamily: 'monospace'),
                      decoration: InputDecoration(
                        labelText: 'NFC UID',
                        labelStyle: TextStyle(color: Colors.amber.shade300),
                        hintText: 'contoh: 04:AB:CD:EF:12:34',
                        hintStyle: TextStyle(color: Colors.white30),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              BorderSide(color: Colors.amber.withOpacity(0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              BorderSide(color: Colors.amber.shade400),
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.05),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading
                            ? null
                            : () => _submitAbsen(_manualUidCtrl.text.trim()),
                        icon: _isLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.send, size: 16),
                        label: Text(
                            _isLoading ? 'Memproses...' : 'Simulasi Absen'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const Spacer(),

            if (_done)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _success
                        ? Colors.green.shade700
                        : Colors.orange.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(_success ? 'Selesai' : 'Kembali',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
