import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/finance_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Catat pengeluaran / modal. Keterangan bisa diketik atau dipilih cepat.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _keterangan = TextEditingController();
  final _amount = TextEditingController();
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _keterangan.dispose();
    _amount.dispose();
    super.dispose();
  }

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

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.trim()) ?? 0;

    if (_keterangan.text.trim().isEmpty) {
      _snack('Isi keterangan pengeluaran terlebih dahulu');
      return;
    }
    if (amount <= 0) {
      _snack('Masukkan nominal terlebih dahulu');
      return;
    }

    setState(() => _saving = true);

    try {
      await context.read<FinanceProvider>().simpanPengeluaran(
            tanggal: _date,
            keterangan: _keterangan.text.trim(),
            total: amount,
          );
      if (!mounted) return;
      _snack('Pengeluaran berhasil disimpan');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catat pengeluaran')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Keterangan'),
            TextField(
              controller: _keterangan,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Contoh: Pembelian bahan baku (tepung, gula)',
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ExpenseCategory.all
                  .map(
                    (c) => ActionChip(
                      label: Text(c, style: const TextStyle(fontSize: 11)),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.garis),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      onPressed: () => setState(() => _keterangan.text = c),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            _label('Nominal'),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              decoration: const InputDecoration(
                prefixText: 'Rp ',
                hintText: '0',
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
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.merah,
                ),
                child: Text(_saving ? 'Menyimpan...' : 'Simpan pengeluaran'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
