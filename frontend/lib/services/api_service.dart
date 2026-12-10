import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'auth_service.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

String describeError(Object e) {
  if (e is ApiException) return e.message;
  if (e is TimeoutException) {
    return 'Server tidak merespons. Pastikan server Laravel menyala.';
  }
  return 'Tidak bisa terhubung ke server. Cek koneksi dan alamat server.';
}

class ApiService {
  static const String _androidHost = '192.168.100.32';

  static String get baseUrl =>
      kIsWeb ? 'http://127.0.0.1:8000/api' : 'http://$_androidHost:8000/api';

  static String? _token;

  static const Duration _timeout = Duration(seconds: 15);

  static Future<void> restoreToken() async {
    _token = await AuthService.ambilToken();
  }

  static void setToken(String? token) {
    _token = token;
  }

  static Map<String, String> get _headers {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_token != null && _token!.isNotEmpty)
        'Authorization': 'Bearer $_token',
    };
  }

  static dynamic _handle(http.Response res) {
    dynamic data;

    try {
      data = res.body.isEmpty ? null : jsonDecode(res.body);
    } catch (_) {
      data = null;
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return data;
    }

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

  static Future<dynamic> _patch(String path, Map<String, dynamic> body) async {
    final res = await http
        .patch(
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

  static Map<String, dynamic> _asMap(dynamic data) =>
      data is Map<String, dynamic> ? data : <String, dynamic>{};

  // ---------- LOGIN ADMIN ----------

  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    final data = _asMap(
      await _post('/login', {'username': username, 'password': password}),
    );

    _token = data['token']?.toString();

    return data;
  }

  // ---------- AUTENTIKASI PELANGGAN ----------

  static Future<Map<String, dynamic>> registerPelanggan({
    required String nama,
    required String noWa,
    required String password,
  }) async {
    final data = _asMap(
      await _post('/pelanggan/register', {
        'nama': nama,
        'no_wa': noWa,
        'password': password,
      }),
    );

    _token = data['token']?.toString();

    return data;
  }

  static Future<Map<String, dynamic>> loginPelanggan({
    required String noWa,
    required String password,
  }) async {
    final data = _asMap(
      await _post('/pelanggan/login', {'no_wa': noWa, 'password': password}),
    );

    _token = data['token']?.toString();

    return data;
  }

  static Future<void> logoutPelanggan(String token) async {
    _token = token;

    await _post('/pelanggan/logout', {});

    _token = null;
    await AuthService.hapusSesi();
  }

  static Future<void> logout() async {
    await _post('/logout', {});

    _token = null;
  }

  // ---------- PESANAN PELANGGAN ----------

  static Future<Map<String, dynamic>> buatPesanan(
    Map<String, dynamic> body,
  ) async {
    return _asMap(await _post('/pesanan', body));
  }

  static Future<List<dynamic>> getPesananSaya() async =>
      _asList(await _get('/pesanan'));

  static Future<Map<String, dynamic>> getPesananSayaDetail(int id) async =>
      _asMap(await _get('/pesanan/$id'));

  // ---------- PESANAN ADMIN ----------

  static Future<List<dynamic>> getPesananAdmin() async =>
      _asList(await _get('/admin/pesanan'));

  static Future<Map<String, dynamic>> getPesananAdminDetail(int id) async =>
      _asMap(await _get('/admin/pesanan/$id'));

  static Future<void> ubahStatusPesanan(int id, String status) async {
    await _patch('/admin/pesanan/$id/status', {'status': status});
  }

  static Future<void> ubahOngkirPesanan(int id, double ongkir) async {
    await _patch('/admin/pesanan/$id/ongkir', {'ongkir': ongkir});
  }

  static Future<void> ubahBayarPesanan(int id, bool sudahDibayar) async {
    await _patch('/admin/pesanan/$id/bayar', {'sudah_dibayar': sudahDibayar});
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

  static Future<void> ubahTersedia(int id, bool tersedia) async {
    await _patch('/produk/$id/tersedia', {'tersedia': tersedia});
  }

  // ---------- PENJUALAN ----------

  static Future<List<dynamic>> getPenjualan() async =>
      _asList(await _get('/penjualan'));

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
