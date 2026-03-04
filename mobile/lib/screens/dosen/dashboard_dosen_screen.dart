import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/api_service.dart';
import 'rekap_absensi_screen.dart';

class DashboardDosenScreen extends StatefulWidget {
  const DashboardDosenScreen({super.key});

  @override
  State<DashboardDosenScreen> createState() => _DashboardDosenScreenState();
}

class _DashboardDosenScreenState extends State<DashboardDosenScreen> {
  List<Map<String, dynamic>> _mataKuliahs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final auth = context.read<AuthService>();
    final api = ApiService(baseUrl: auth.baseUrl, token: auth.token!);
    try {
      final data = await api.getMataKuliah();
      setState(() {
        _mataKuliahs = data;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1B2A),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dashboard Dosen',
                style: TextStyle(color: Colors.white, fontSize: 18)),
            Text(auth.user?.name ?? '',
                style: TextStyle(color: Colors.blue.shade300, fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: auth.logout,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.blue))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text('Mata Kuliah Anda',
                      style: TextStyle(
                          color: Colors.blue.shade300,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                  const SizedBox(height: 12),
                  ..._mataKuliahs.map(_buildMKCard),
                ],
              ),
            ),
    );
  }

  Widget _buildMKCard(Map<String, dynamic> mk) {
    final jadwals = List<Map<String, dynamic>>.from(mk['jadwals'] ?? []);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: ExpansionTile(
        iconColor: Colors.blue.shade300,
        collapsedIconColor: Colors.white54,
        title: Text(mk['nama'] ?? '',
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15)),
        subtitle: Text('${mk['kode']} • ${mk['sks']} SKS',
            style: TextStyle(color: Colors.blue.shade300, fontSize: 12)),
        children: jadwals.isNotEmpty
            ? jadwals.map((j) => _buildJadwalTile(mk, j)).toList()
            : [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Belum ada jadwal',
                      style: TextStyle(color: Colors.white38)),
                ),
              ],
      ),
    );
  }

  Widget _buildJadwalTile(Map mk, Map j) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.blue.shade800.withOpacity(0.5),
        child: Text(j['hari'].toString().substring(0, 2),
            style: const TextStyle(
                color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
      ),
      title: Text('${j['hari']}  ${j['jam_mulai']} – ${j['jam_selesai']}',
          style: const TextStyle(color: Colors.white, fontSize: 13)),
      subtitle: Text(j['ruangan'],
          style: TextStyle(color: Colors.blue.shade300, fontSize: 12)),
      trailing: IconButton(
        icon: Icon(Icons.list_alt, color: Colors.blue.shade300),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RekapAbsensiScreen(
                jadwalId: j['id'],
                mataKuliahNama: mk['nama'],
              ),
            ),
          );
        },
      ),
    );
  }
}
