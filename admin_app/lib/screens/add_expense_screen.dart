import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/finance_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Catat pengeluaran / modal.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _namaPengeluaran = TextEditingController();
  final _amount = TextEditingController();

  DateTime _date = DateTime.now();
  String _kategori = ExpenseCategory.bahanBaku;
  bool _saving = false;

  @override
  void dispose() {
    _namaPengeluaran.dispose();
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

    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _save() async {
    final nama = _namaPengeluaran.text.trim();
    final amount = double.tryParse(_amount.text.trim()) ?? 0;

    if (nama.isEmpty) {
      _snack('Isi nama pengeluaran terlebih dahulu');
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
        namaPengeluaran: nama,
        kategori: _kategori,
        total: amount,
      );

      if (!mounted) return;

      _snack('Pengeluaran berhasil disimpan');
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      _snack(describeError(e));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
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
            _label('Nama Pengeluaran'),
            TextField(
              controller: _namaPengeluaran,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Contoh: Pembelian tepung dan gula',
              ),
            ),

            const SizedBox(height: 16),

            _label('Kategori'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ExpenseCategory.all.map((c) {
                final selected = _kategori == c;

                return ChoiceChip(
                  label: Text(c, style: const TextStyle(fontSize: 11)),
                  selected: selected,
                  selectedColor: AppColors.merah.withValues(alpha: 0.12),
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: selected ? AppColors.merah : AppColors.garis,
                  ),
                  onSelected: (_) {
                    setState(() => _kategori = c);
                  },
                );
              }).toList(),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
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
