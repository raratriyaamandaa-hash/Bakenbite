import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Mengubah error apa pun menjadi pesan yang mudah dipahami.
String describeError(Object e) {
  if (e is ApiException) return e.message;
  if (e is TimeoutException) {
    return 'Server tidak merespons. Pastikan server Laravel menyala.';
  }
  return 'Tidak bisa terhubung ke server. Cek koneksi dan alamat server.';
}

class ApiService {
  // ===========================================================
  // ALAMAT SERVER
  // - Chrome/Edge di laptop yang sama dengan Laravel: 127.0.0.1
  // - HP Android lewat Wi-Fi: isi IP laptop (cek dengan "ipconfig")
  // - HP Android lewat kabel USB + "adb reverse tcp:8000 tcp:8000":
  //   isi dengan '127.0.0.1'
  // ===========================================================
  static const String _androidHost = '192.168.100.32';

  static String get baseUrl =>
      kIsWeb ? 'http://127.0.0.1:8000/api' : 'http://$_androidHost:8000/api';

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static const Duration _timeout = Duration(seconds: 15);

  static dynamic _handle(http.Response res) {
    dynamic data;
    try {
      data = res.body.isEmpty ? null : jsonDecode(res.body);
    } catch (_) {
      data = null;
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    var msg = 'Server error (${res.statusCode})';
    if (data is Map && data['message'] != null) {
      msg = data['message'].toString();
    }
    throw ApiException(msg);
  }

  static Future<dynamic> _get(String path) async {
    final res = await http
        .get(Uri.parse('$baseUrl$path'), headers: _headers)
        .timeout(_timeout);
    return _handle(res);
  }

  static Future<dynamic> _post(String path, Map<String, dynamic> body) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl$path'),
          headers: _headers,
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    return _handle(res);
  }

  static Future<dynamic> _put(String path, Map<String, dynamic> body) async {
    final res = await http
        .put(
          Uri.parse('$baseUrl$path'),
          headers: _headers,
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    return _handle(res);
  }

  static Future<dynamic> _delete(String path) async {
    final res = await http
        .delete(Uri.parse('$baseUrl$path'), headers: _headers)
        .timeout(_timeout);
    return _handle(res);
  }

  static List<dynamic> _asList(dynamic data) =>
      data is List ? data : <dynamic>[];

  // ---------- LOGIN ----------
  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    final data = await _post('/login', {
      'username': username,
      'password': password,
    });
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  // ---------- AUTENTIKASI PELANGGAN ----------

  // Registrasi pelanggan
  static Future<Map<String, dynamic>> registerPelanggan({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await _post('/pelanggan/register', {
      'name': name,
      'email': email,
      'password': password,
    });

    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  // Login pelanggan
  static Future<Map<String, dynamic>> loginPelanggan({
    required String email,
    required String password,
  }) async {
    final data = await _post('/pelanggan/login', {
      'email': email,
      'password': password,
    });

    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  // Logout pelanggan
  static Future<void> logoutPelanggan(String token) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/pelanggan/logout'),
          headers: {..._headers, 'Authorization': 'Bearer $token'},
        )
        .timeout(_timeout);

    _handle(res);
  }

  // ---------- PRODUK ----------
  static Future<List<dynamic>> getProduk() async =>
      _asList(await _get('/produk'));

  static Future<void> tambahProduk(String nama, double harga) async {
    await _post('/produk', {'nama_produk': nama, 'harga': harga});
  }

  static Future<void> ubahProduk(int id, String nama, double harga) async {
    await _put('/produk/$id', {'nama_produk': nama, 'harga': harga});
  }

  static Future<void> hapusProduk(int id) async {
    await _delete('/produk/$id');
  }

  // ---------- PENJUALAN ----------
  static Future<List<dynamic>> getPenjualan() async =>
      _asList(await _get('/penjualan'));

  /// Mengembalikan id_penjualan yang baru dibuat.
  static Future<int> tambahPenjualan({
    required String tanggal,
    required String pelanggan,
    required double total,
  }) async {
    final data = await _post('/penjualan', {
      'tanggal_penjualan': tanggal,
      'nama_pelanggan': pelanggan,
      'total_harga': total,
    });
    if (data is Map && data['data'] is Map) {
      final id = (data['data'] as Map)['id_penjualan'];
      if (id is num) return id.toInt();
      return int.tryParse(id.toString()) ?? 0;
    }
    throw ApiException('Balasan server tidak berisi id penjualan.');
  }

  static Future<void> tambahDetail({
    required int idPenjualan,
    required int idProduk,
    required int jumlah,
    required double hargaSatuan,
    required double subtotal,
  }) async {
    await _post('/detail-penjualan', {
      'id_penjualan': idPenjualan,
      'id_produk': idProduk,
      'jumlah': jumlah,
      'harga_satuan': hargaSatuan,
      'subtotal': subtotal,
    });
  }

  static Future<void> hapusPenjualan(int id) async {
    await _delete('/penjualan/$id');
  }

  // ---------- PENGELUARAN ----------
  static Future<List<dynamic>> getPengeluaran() async =>
      _asList(await _get('/pengeluaran'));

  static Future<void> tambahPengeluaran({
    required int idPenjualan,
    required String kategori,
    required String tanggal,
    required double total,
  }) async {
    await _post('/pengeluaran', {
      'id_penjualan': idPenjualan,
      'kategori': kategori,
      'tanggal_pengeluaran': tanggal,
      'total_jumlah': total,
    });
  }

  static Future<void> hapusPengeluaran(int id) async {
    await _delete('/pengeluaran/$id');
  }
}
