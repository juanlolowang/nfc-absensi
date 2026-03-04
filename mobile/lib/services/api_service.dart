import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/models.dart';

class ApiService {
  final String baseUrl;
  final String token;

  ApiService({required this.baseUrl, required this.token});

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

  // ─── Mahasiswa ──────────────────────────────────────────────────────────────

  Future<List<JadwalModel>> getJadwal() async {
    final res = await http.get(
      Uri.parse('$baseUrl/mahasiswa/jadwal'),
      headers: _headers,
    );

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      return (body['jadwals'] as List)
          .map((j) => JadwalModel.fromJson(j))
          .toList();
    }
    throw Exception('Gagal mengambil jadwal');
  }

  Future<Map<String, dynamic>> submitAbsen({
    required String nfcUid,
    double? latitude,
    double? longitude,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/mahasiswa/absen'),
      headers: _headers,
      body: jsonEncode({
        'nfc_uid': nfcUid,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      }),
    );

    final body = jsonDecode(res.body);
    if (res.statusCode == 200) {
      return body;
    }
    throw Exception(body['message'] ?? 'Absensi gagal');
  }

  Future<List<AbsensiModel>> getRiwayat() async {
    final res = await http.get(
      Uri.parse('$baseUrl/mahasiswa/riwayat'),
      headers: _headers,
    );

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      return (body['riwayat'] as List)
          .map((a) => AbsensiModel.fromJson(a))
          .toList();
    }
    throw Exception('Gagal mengambil riwayat');
  }

  // ─── Dosen ──────────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getMataKuliah() async {
    final res = await http.get(
      Uri.parse('$baseUrl/dosen/mata-kuliah'),
      headers: _headers,
    );

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      return List<Map<String, dynamic>>.from(body['mata_kuliahs']);
    }
    throw Exception('Gagal mengambil mata kuliah');
  }

  Future<Map<String, dynamic>> getAbsensiJadwal(
      int jadwalId, String tanggal) async {
    final res = await http.get(
      Uri.parse('$baseUrl/dosen/absensi/$jadwalId?tanggal=$tanggal'),
      headers: _headers,
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    throw Exception('Gagal mengambil absensi');
  }
}
