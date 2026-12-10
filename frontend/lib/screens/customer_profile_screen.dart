import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'customer_auth_screen.dart';

class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  String? _nama;
  String? _noWa;
  bool _isLoading = true;

  bool get _sudahLogin => _nama != null && _nama!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadProfil();
  }

  Future<void> _loadProfil() async {
    final nama = await AuthService.ambilNama();
    final noWa = await AuthService.ambilNoWa();

    if (!mounted) return;

    setState(() {
      _nama = nama;
      _noWa = noWa;
      _isLoading = false;
    });
  }

  Future<void> _bukaAuth({required bool isLogin}) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerAuthScreen(initialIsLogin: isLogin),
      ),
    );

    if (berhasil == true) {
      await _loadProfil();
    }
  }

  Future<void> _logout() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah kamu yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    final token = await AuthService.ambilToken();

    try {
      if (token != null && token.isNotEmpty) {
        await ApiService.logoutPelanggan(token);
      }
    } catch (_) {
      // Sesi lokal tetap dihapus jika server tidak dapat dihubungi.
    }

    await AuthService.hapusSesi();

    if (!mounted) return;

    setState(() {
      _nama = null;
      _noWa = null;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Berhasil logout')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            color: AppColors.coklatTua,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.coklatTua),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _sudahLogin
          ? _buildProfilAktif()
          : _buildProfilTamu(),
    );
  }

  Widget _buildProfilTamu() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.cream,
              child: Icon(
                Icons.person_outline,
                size: 55,
                color: AppColors.coklatTua,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Selamat Datang!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.coklatTua,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Login atau daftar untuk mengakses akun Bake N\' Bite kamu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.abu),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _bukaAuth(isLogin: true),
                child: const Text('Login'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _bukaAuth(isLogin: false),
                child: const Text('Daftar Akun'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilAktif() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 30),
          const CircleAvatar(
            radius: 48,
            backgroundColor: AppColors.cream,
            child: Icon(Icons.person, size: 55, color: AppColors.coklatTua),
          ),
          const SizedBox(height: 16),
          Text(
            _nama!,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.coklatTua,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pelanggan Bake N\' Bite',
            style: TextStyle(color: AppColors.abu),
          ),
          const SizedBox(height: 30),
          Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(
                Icons.person_outline,
                color: AppColors.coklatTua,
              ),
              title: const Text('Nama'),
              subtitle: Text(_nama!),
            ),
          ),
          Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(
                Icons.phone_android,
                color: AppColors.coklatTua,
              ),
              title: const Text('Nomor WhatsApp'),
              subtitle: Text(_noWa ?? '-'),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
