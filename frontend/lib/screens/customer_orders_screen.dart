import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/format.dart';
import '../theme/app_theme.dart';

class CustomerOrdersScreen extends StatefulWidget {
  const CustomerOrdersScreen({super.key});

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  late Future<List<Pesanan>> _pesananFuture;

  @override
  void initState() {
    super.initState();
    _muatPesanan();
  }

  void _muatPesanan() {
    _pesananFuture = ApiService.getPesananSaya().then(
      (data) => data
          .whereType<Map>()
          .map((e) => Pesanan.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'menunggu':
        return 'Menunggu konfirmasi';
      case 'dibuat':
        return 'Sedang dibuat';
      case 'siap':
        return 'Siap diambil';
      case 'selesai':
        return 'Selesai';
      case 'ditolak':
        return 'Ditolak';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'selesai':
        return Colors.green;
      case 'ditolak':
        return Colors.red;
      case 'siap':
        return Colors.teal;
      case 'dibuat':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  String _rupiah(double value) {
    return formatRupiah(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.coklatTua,
        elevation: 0,
      ),
      body: FutureBuilder<List<Pesanan>>(
        future: _pesananFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Gagal memuat pesanan.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(_muatPesanan);
                    },
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          final pesanan = snapshot.data ?? [];

          if (pesanan.isEmpty) {
            return const Center(child: Text('Belum ada pesanan.'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(_muatPesanan);
              await _pesananFuture;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pesanan.length,
              itemBuilder: (context, index) {
                final p = pesanan[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Pesanan #${p.id}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              _statusLabel(p.status),
                              style: TextStyle(
                                color: _statusColor(p.status),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        ...p.items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.namaProduk} x${item.jumlah}',
                                  ),
                                ),
                                Text(_rupiah(item.subtotal)),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Subtotal'),
                            Text(_rupiah(p.subtotal)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total'),
                            Text(
                              p.total == null
                                  ? 'Menunggu ongkir'
                                  : _rupiah(p.total!),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.coklatTua,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Pembayaran: ${p.metodeBayar.toUpperCase()}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
