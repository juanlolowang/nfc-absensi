import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/api_service.dart';

class RekapAbsensiScreen extends StatefulWidget {
  final int jadwalId;
  final String mataKuliahNama;

  const RekapAbsensiScreen({
    super.key,
    required this.jadwalId,
    required this.mataKuliahNama,
  });

  @override
  State<RekapAbsensiScreen> createState() => _RekapAbsensiScreenState();
}

class _RekapAbsensiScreenState extends State<RekapAbsensiScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _load() async {
    setState(() => _loading = true);
    final auth = context.read<AuthService>();
    final api = ApiService(baseUrl: auth.baseUrl, token: auth.token!);
    try {
      final data = await api.getAbsensiJadwal(
          widget.jadwalId, _formatDate(_selectedDate));
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(primary: Colors.blue.shade400)),
        child: child!,
      ),
    );
    if (picked != null) {
      _selectedDate = picked;
      _load();
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'hadir':
        return Colors.green;
      case 'terlambat':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1B2A),
        elevation: 0,
        title: Text(widget.mataKuliahNama,
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          TextButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today,
                size: 16, color: Colors.blue),
            label: Text(_formatDate(_selectedDate),
                style: const TextStyle(color: Colors.blue)),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.blue))
          : _data == null
              ? const Center(
                  child: Text('Gagal memuat data',
                      style: TextStyle(color: Colors.white38)))
              : Column(
                  children: [
                    // Summary Bar
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.08)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _statChip('Hadir',
                              (_data!['absensi'] as List)
                                  .where((a) => a['status'] == 'hadir')
                                  .length,
                              Colors.green),
                          _statChip('Terlambat',
                              (_data!['absensi'] as List)
                                  .where((a) => a['status'] == 'terlambat')
                                  .length,
                              Colors.orange),
                          _statChip(
                              'Total', _data!['total'] ?? 0, Colors.blue),
                        ],
                      ),
                    ),
                    // List
                    Expanded(
                      child: ListView.builder(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: (_data!['absensi'] as List).length,
                        itemBuilder: (ctx, i) {
                          final a =
                              (_data!['absensi'] as List)[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    Colors.blue.shade800.withOpacity(0.4),
                                child: Text(
                                  (i + 1).toString(),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13),
                                ),
                              ),
                              title: Text(a['nama'],
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 14)),
                              subtitle: Text(a['nim'],
                                  style: TextStyle(
                                      color: Colors.blue.shade300,
                                      fontSize: 12)),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _statusColor(a['status'])
                                      .withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  a['status'],
                                  style: TextStyle(
                                      color: _statusColor(a['status']),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _statChip(String label, int value, Color color) {
    return Column(
      children: [
        Text(value.toString(),
            style: TextStyle(
                color: color, fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }
}
