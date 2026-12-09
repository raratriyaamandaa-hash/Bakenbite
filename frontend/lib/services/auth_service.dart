import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'pelanggan_token';
  static const String _nameKey = 'pelanggan_name';
  static const String _emailKey = 'pelanggan_email';

  // Menyimpan sesi pelanggan
  static Future<void> simpanSesi({
    required String token,
    required String name,
    required String email,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _nameKey, value: name);
    await _storage.write(key: _emailKey, value: email);
  }

  // Mengambil token pelanggan
  static Future<String?> ambilToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Mengambil nama pelanggan
  static Future<String?> ambilNama() async {
    return await _storage.read(key: _nameKey);
  }

  // Mengambil email pelanggan
  static Future<String?> ambilEmail() async {
    return await _storage.read(key: _emailKey);
  }

  // Menghapus sesi pelanggan
  static Future<void> hapusSesi() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _nameKey);
    await _storage.delete(key: _emailKey);
  }
}
