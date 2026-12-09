import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/finance_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

class _Line {
  int? produkId;
  final TextEditingController qty = TextEditingController(text: '1');

  int get jumlah => int.tryParse(qty.text.trim()) ?? 0;
}

/// Catat penjualan: pilih produk + jumlah beli, total dihitung otomatis.
class AddSaleScreen extends StatefulWidget {
  const AddSaleScreen({super.key});

  @override
  State<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends State<AddSaleScreen> {
  final _customer = TextEditingController();
  final List<_Line> _lines = [_Line()];
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _customer.dispose();
    for (final l in _lines) {
      l.qty.dispose();
    }
    super.dispose();
  }

  Produk? _produkOf(List<Produk> list, int? id) {
    if (id == null) return null;
    for (final p in list) {
      if (p.id == id) return p;
    }
    return null;
  }

  double _subtotal(List<Produk> list, _Line l) {
    final p = _produkOf(list, l.produkId);
    if (p == null) return 0;
    return p.harga * l.jumlah;
  }

  double _total(List<Produk> list) =>
      _lines.fold(0.0, (s, l) => s + _subtotal(list, l));

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _save(List<Produk> produk) async {
    if (_customer.text.trim().isEmpty) {
      _snack('Masukkan nama pelanggan terlebih dahulu');
      return;
    }

    final items = <SaleLineInput>[];
    for (final l in _lines) {
      final p = _produkOf(produk, l.produkId);
      if (p == null) {
        _snack('Pilih produk pada setiap baris');
        return;
      }
      if (l.jumlah <= 0) {
        _snack('Jumlah beli minimal 1');
        return;
      }
      items.add(SaleLineInput(produkId: p.id, jumlah: l.jumlah, harga: p.harga));
    }

    setState(() => _saving = true);

    try {
      await context.read<FinanceProvider>().simpanPenjualan(
            tanggal: _date,
            pelanggan: _customer.text.trim(),
            items: items,
          );
      if (!mounted) return;
      _snack('Penjualan berhasil disimpan');
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      _snack(describeError(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          t,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
      );

  Widget _lineCard(List<Produk> produk, _Line l, int index) {
    final subtotal = _subtotal(produk, l);
    final selected = _produkOf(produk, l.produkId);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      isExpanded: true,
                      value: selected?.id,
                      hint: const Text(
                        'Pilih produk',
                        style: TextStyle(fontSize: 13),
                      ),
                      items: produk
                          .map(
                            (p) => DropdownMenuItem<int>(
                              value: p.id,
                              child: Text(
                                '${p.nama} - ${formatRupiah(p.harga)}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => l.produkId = v),
                    ),
                  ),
                ),
              ),
              if (_lines.length > 1)
                IconButton(
                  tooltip: 'Hapus baris',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.merah,
                  ),
                  onPressed: () {
                    setState(() {
                      final removed = _lines.removeAt(index);
                      removed.qty.dispose();
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text('Jumlah', style: TextStyle(fontSize: 12)),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.remove_circle_outline),
                color: AppColors.coklatSusu,
                onPressed: () {
                  final n = l.jumlah;
                  if (n > 1) setState(() => l.qty.text = '${n - 1}');
                },
              ),
              SizedBox(
                width: 60,
                child: TextField(
                  controller: l.qty,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: AppColors.cream,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.add_circle_outline),
                color: AppColors.coklatSusu,
                onPressed: () => setState(() => l.qty.text = '${l.jumlah + 1}'),
              ),
            ],
          ),
          const Divider(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtotal',
                style: TextStyle(fontSize: 12, color: AppColors.abu),
              ),
              Text(
                formatRupiah(subtotal),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.coklatTua,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final produk = context.watch<FinanceProvider>().produk;
    final total = _total(produk);

    return Scaffold(
      appBar: AppBar(title: const Text('Catat penjualan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Nama pelanggan'),
            TextField(
              controller: _customer,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Contoh: Rara',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 14),
            _label('Tanggal'),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: AppColors.abu,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatDateNum(_date),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            _label('Produk yang dibeli'),
            if (produk.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.merahBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Belum ada produk. Buka menu Produk lalu tambahkan produk '
                  'terlebih dahulu.',
                  style: TextStyle(fontSize: 12, color: AppColors.coklatTua),
                ),
              )
            else ...[
              for (var i = 0; i < _lines.length; i++)
                _lineCard(produk, _lines[i], i),
              OutlinedButton.icon(
                onPressed: () => setState(() => _lines.add(_Line())),
                icon: const Icon(Icons.add),
                label: const Text('Tambah produk lain'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.coklatTua,
                  side: const BorderSide(color: AppColors.coklatSusu),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.coklatTua,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total penjualan (otomatis)',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatRupiah(total),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_saving || produk.isEmpty) ? null : () => _save(produk),
                child: Text(_saving ? 'Menyimpan...' : 'Simpan penjualan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
