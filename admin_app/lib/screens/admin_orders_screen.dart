import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  late Future<List<Pesanan>> _future;
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    _muat();
  }

  void _muat() {
    _future = ApiService.getPesananAdmin().then(
      (data) => data
          .whereType<Map>()
          .map((e) => Pesanan.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Future<void> _refresh() async {
    setState(_muat);
    await _future;
  }

  String _status(String value) {
    switch (value) {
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
        return value;
    }
  }

  Color _warnaStatus(String value) {
    switch (value) {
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

  Future<void> _ubahStatus(Pesanan p, String status) async {
    try {
      await ApiService.ubahStatusPesanan(p.id, status);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status pesanan #${p.id} diperbarui.')),
      );
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(describeError(e))));
    }
  }

  Future<void> _aturOngkir(Pesanan p) async {
    final controller = TextEditingController(
      text: p.ongkir?.toStringAsFixed(0) ?? '',
    );

    final nilai = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Atur ongkir'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Ongkir (Rp)',
            hintText: 'Contoh: 5000',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text.trim());
              if (value != null && value >= 0) {
                Navigator.pop(ctx, value);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    controller.dispose();
    if (nilai == null) return;

    try {
      await ApiService.ubahOngkirPesanan(p.id, nilai);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ongkir berhasil diperbarui.')),
      );
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(describeError(e))));
    }
  }

  Future<void> _ubahPembayaran(Pesanan p, bool value) async {
    try {
      await ApiService.ubahBayarPesanan(p.id, value);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pembayaran diperbarui.')));
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(describeError(e))));
    }
  }

  Widget _kartu(Pesanan p) {
    final terminal = p.status == 'selesai' || p.status == 'ditolak';

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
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
                Flexible(
                  child: Text(
                    _status(p.status),
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: _warnaStatus(p.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Text('Pelanggan: ${p.namaPemesan}'),
            Text('No. WhatsApp: ${p.noWa}'),
            Text('Pengambilan: ${p.pengambilan}'),
            if (p.alamat?.isNotEmpty == true) Text('Alamat: ${p.alamat}'),
            const SizedBox(height: 10),
            ...p.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text('${item.namaProduk} x${item.jumlah}')),
                    Text(formatRupiah(item.subtotal)),
                  ],
                ),
              ),
            ),
            const Divider(height: 24),
            _baris('Subtotal', formatRupiah(p.subtotal)),
            _baris(
              'Ongkir',
              p.ongkir == null ? 'Belum diatur' : formatRupiah(p.ongkir!),
            ),
            _baris(
              'Total',
              p.total == null ? 'Belum tersedia' : formatRupiah(p.total!),
              bold: true,
            ),
            _baris('Pembayaran', p.metodeBayar.toUpperCase()),
            _baris(
              'Status bayar',
              p.sudahDibayar ? 'Sudah dibayar' : 'Belum dibayar',
            ),
            if (!terminal) ...[
              const SizedBox(height: 12),
              if (p.pengambilan == 'diantar')
                OutlinedButton.icon(
                  onPressed: () => _aturOngkir(p),
                  icon: const Icon(Icons.delivery_dining),
                  label: const Text('Atur ongkir'),
                ),
              OutlinedButton.icon(
                onPressed: p.total == null
                    ? null
                    : () => _ubahPembayaran(p, !p.sudahDibayar),
                icon: Icon(
                  p.sudahDibayar
                      ? Icons.check_circle_outline
                      : Icons.payments_outlined,
                ),
                label: Text(
                  p.sudahDibayar
                      ? 'Tandai belum dibayar'
                      : 'Tandai sudah dibayar',
                ),
              ),
              DropdownButtonFormField<String>(
                initialValue: p.status,
                decoration: const InputDecoration(
                  labelText: 'Ubah status pesanan',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'menunggu',
                    child: Text('Menunggu konfirmasi'),
                  ),
                  DropdownMenuItem(
                    value: 'dibuat',
                    child: Text('Sedang dibuat'),
                  ),
                  DropdownMenuItem(value: 'siap', child: Text('Siap diambil')),
                  DropdownMenuItem(value: 'selesai', child: Text('Selesai')),
                  DropdownMenuItem(value: 'ditolak', child: Text('Ditolak')),
                ],
                onChanged: (value) {
                  if (value != null && value != p.status) {
                    _ubahStatus(p, value);
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _baris(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: bold ? AppColors.coklatTua : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Pesanan Masuk'),
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.coklatTua,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: FutureBuilder<List<Pesanan>>(
        future: _future,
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
                  ElevatedButton(
                    onPressed: _refresh,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          final semua = snapshot.data ?? [];
          final daftar = _filter == 'Semua'
              ? semua
              : semua.where((p) => p.status == _filter).toList();

          if (semua.isEmpty) {
            return const Center(child: Text('Belum ada pesanan masuk.'));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final item in [
                        ('Semua', 'Semua'),
                        ('menunggu', 'Menunggu'),
                        ('dibuat', 'Dibuat'),
                        ('siap', 'Siap'),
                        ('selesai', 'Selesai'),
                        ('ditolak', 'Ditolak'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(item.$2),
                            selected: _filter == item.$1,
                            onSelected: (_) {
                              setState(() => _filter = item.$1);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (daftar.isEmpty)
                  const Center(
                    child: Text('Tidak ada pesanan pada status ini.'),
                  )
                else
                  ...daftar.map(_kartu),
              ],
            ),
          );
        },
      ),
    );
  }
}
