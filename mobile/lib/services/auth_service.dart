import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class AuthService extends ChangeNotifier {
  // Chrome/macOS: 'http://localhost:8000/api/v1'
  // Android emulator: 'http://10.0.2.2:8000/api/v1'
  // Android device (USB): 'http://192.168.x.x:8000/api/v1'
  static const String _baseUrl = 'http://localhost:8000/api/v1';

  String? _token;
  UserModel? _user;

  bool get isLoggedIn => _token != null;
  String? get role => _user?.role;
  UserModel? get user => _user;
  String? get token => _token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  /// Initialize from saved token
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    if (_token != null) {
      try {
        await fetchMe();
      } catch (_) {
        await logout();
      }
    }
  }

  Future<void> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      _token = body['token'];
      _user = UserModel.fromJson(body['user']);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);

      notifyListeners();
    } else {
      final body = jsonDecode(res.body);
      throw Exception(body['message'] ?? 'Login gagal');
    }
  }

  Future<void> fetchMe() async {
    final res = await http.get(
      Uri.parse('$_baseUrl/auth/me'),
      headers: _headers,
    );

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      _user = UserModel.fromJson(body['user']);
      notifyListeners();
    } else {
      throw Exception('Gagal mengambil profil');
    }
  }

  Future<void> logout() async {
    if (_token != null) {
      try {
        await http.post(Uri.parse('$_baseUrl/auth/logout'), headers: _headers);
      } catch (_) {}
    }
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }

  String get baseUrl => _baseUrl;
}
