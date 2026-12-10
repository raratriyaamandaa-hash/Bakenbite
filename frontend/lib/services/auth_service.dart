import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'pelanggan_token';
  static const String _nameKey = 'pelanggan_name';
  static const String _noWaKey = 'pelanggan_no_wa';

  // Menyimpan sesi pelanggan
  static Future<void> simpanSesi({
    required String token,
    required String name,
    required String noWa,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _nameKey, value: name);
    await _storage.write(key: _noWaKey, value: noWa);
  }

  // Mengambil token pelanggan
  static Future<String?> ambilToken() async {
    return _storage.read(key: _tokenKey);
  }

  // Mengambil nama pelanggan
  static Future<String?> ambilNama() async {
    return _storage.read(key: _nameKey);
  }

  // Mengambil nomor WhatsApp pelanggan
  static Future<String?> ambilNoWa() async {
    return _storage.read(key: _noWaKey);
  }

  // Kompatibilitas sementara dengan kode lama
  static Future<String?> ambilEmail() async {
    return ambilNoWa();
  }

  // Menghapus sesi pelanggan
  static Future<void> hapusSesi() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _nameKey);
    await _storage.delete(key: _noWaKey);
  }
}
