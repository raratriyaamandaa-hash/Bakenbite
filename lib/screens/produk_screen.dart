import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/finance_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Membuka form tambah / ubah produk dari mana saja.
Future<void> showProdukForm(BuildContext context, {Produk? produk}) async {
  final result = await showDialog<_ProdukInput>(
    context: context,
    builder: (_) => _ProdukDialog(produk: produk),
  );
  if (result == null || !context.mounted) return;

  final fin = context.read<FinanceProvider>();
  final messenger = ScaffoldMessenger.of(context);

  try {
    if (produk == null) {
      await fin.tambahProduk(result.nama, result.harga);
      messenger.showSnackBar(
        const SnackBar(content: Text('Produk berhasil ditambahkan')),
      );
    } else {
      await fin.ubahProduk(produk.id, result.nama, result.harga);
      messenger.showSnackBar(
        const SnackBar(content: Text('Produk berhasil diperbarui')),
      );
    }
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(describeError(e))));
  }
}

class ProdukScreen extends StatelessWidget {
  const ProdukScreen({super.key});

  Future<void> _hapus(BuildContext context, Produk p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Hapus produk?',
          style: TextStyle(
            color: AppColors.coklatTua,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          '"${p.nama}" akan dihapus. Rincian penjualan yang memakai produk ini '
          'juga ikut terhapus dari laporan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.merah)),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<FinanceProvider>().hapusProduk(p.id);
      messenger.showSnackBar(
        const SnackBar(content: Text('Produk berhasil dihapus')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(describeError(e))));
    }
  }

  Future<void> _contoh(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<FinanceProvider>().tambahProdukContoh();
      messenger.showSnackBar(
        const SnackBar(content: Text('Produk contoh ditambahkan')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(describeError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();
    final list = fin.produk;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Produk'),
        actions: [
          IconButton(
            tooltip: 'Tambah produk',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => showProdukForm(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<FinanceProvider>().loadAll(),
        child: list.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(30),
                children: [
                  const SizedBox(height: 60),
                  const Icon(
                    Icons.cookie_outlined,
                    size: 56,
                    color: AppColors.coklatSusu,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    fin.isLoading ? 'Memuat produk...' : 'Belum ada produk',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.coklatTua,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    fin.error ??
                        'Tambahkan produk dulu supaya bisa dipilih saat '
                            'mencatat penjualan.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.abu, fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => showProdukForm(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah produk'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => _contoh(context),
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: const Text('Isi 4 produk contoh'),
                  ),
                ],
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final p = list[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.035),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding:
                          const EdgeInsets.fromLTRB(14, 4, 6, 4),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.cookie_outlined,
                          color: AppColors.coklatSusu,
                          size: 22,
                        ),
                      ),
                      title: Text(
                        p.nama,
                        style: const TextStyle(
                          color: AppColors.coklatTua,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${formatRupiah(p.harga)} / pcs',
                        style: const TextStyle(
                          color: AppColors.abu,
                          fontSize: 12,
                        ),
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') {
                            showProdukForm(context, produk: p);
                          } else {
                            _hapus(context, p);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Ubah')),
                          PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _ProdukInput {
  final String nama;
  final double harga;

  const _ProdukInput(this.nama, this.harga);
}

class _ProdukDialog extends StatefulWidget {
  final Produk? produk;

  const _ProdukDialog({this.produk});

  @override
  State<_ProdukDialog> createState() => _ProdukDialogState();
}

class _ProdukDialogState extends State<_ProdukDialog> {
  late final TextEditingController _nama;
  late final TextEditingController _harga;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.produk?.nama ?? '');
    _harga = TextEditingController(
      text: widget.produk == null ? '' : widget.produk!.harga.round().toString(),
    );
  }

  @override
  void dispose() {
    _nama.dispose();
    _harga.dispose();
    super.dispose();
  }

  void _simpan() {
    final nama = _nama.text.trim();
    final harga = double.tryParse(_harga.text.trim()) ?? 0;

    if (nama.isEmpty) {
      setState(() => _error = 'Nama produk wajib diisi');
      return;
    }
    if (harga <= 0) {
      setState(() => _error = 'Harga harus lebih dari 0');
      return;
    }
    Navigator.pop(context, _ProdukInput(nama, harga));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        widget.produk == null ? 'Tambah produk' : 'Ubah produk',
        style: const TextStyle(
          color: AppColors.coklatTua,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nama,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama produk',
              hintText: 'Contoh: Brownies Bite',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _harga,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Harga per pcs',
              prefixText: 'Rp ',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: const TextStyle(color: AppColors.merah, fontSize: 12),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _simpan,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
