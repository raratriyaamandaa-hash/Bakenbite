import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/finance_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'dashboard_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'Semua';
  String _search = '';

  Future<bool> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Hapus pengeluaran?',
          style: TextStyle(
            color: AppColors.coklatTua,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text('Data yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.merah),
            ),
          ),
        ],
      ),
    );

    return ok ?? false;
  }

  // EDIT PENGELUARAN
  Future<void> _editExpense(Txn t) async {
    final pageContext = context;
    final fin = pageContext.read<FinanceProvider>();

    final expense = fin.expenses.firstWhere((e) => e.id == t.id);

    final namaPengeluaran = TextEditingController(
      text: expense.namaPengeluaran,
    );

    final nominal = TextEditingController(
      text: expense.total.toStringAsFixed(0),
    );

    DateTime tanggal = expense.tanggal;
    String kategori = expense.kategori;
    bool saving = false;

    try {
      await showDialog<void>(
        context: pageContext,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Text(
                'Edit pengeluaran',
                style: TextStyle(
                  color: AppColors.coklatTua,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Nama Pengeluaran'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: namaPengeluaran,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Nama pengeluaran',
                      ),
                    ),

                    const SizedBox(height: 14),

                    const Text('Kategori'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: ExpenseCategory.all.map((c) {
                        return ChoiceChip(
                          label: Text(c, style: const TextStyle(fontSize: 11)),
                          selected: kategori == c,
                          selectedColor: AppColors.merah.withValues(
                            alpha: 0.12,
                          ),
                          onSelected: (_) {
                            setDialogState(() {
                              kategori = c;
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 14),

                    const Text('Nominal'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nominal,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(prefixText: 'Rp '),
                    ),

                    const SizedBox(height: 14),

                    const Text('Tanggal'),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: tanggal,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );

                        if (picked != null) {
                          setDialogState(() {
                            tanggal = picked;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text(formatDateNum(tanggal)),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final nama = namaPengeluaran.text.trim();
                          final amount =
                              double.tryParse(nominal.text.trim()) ?? 0;

                          if (nama.isEmpty || amount <= 0) {
                            ScaffoldMessenger.of(pageContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Lengkapi nama pengeluaran dan nominal',
                                ),
                              ),
                            );
                            return;
                          }

                          setDialogState(() {
                            saving = true;
                          });

                          try {
                            await fin.ubahPengeluaran(
                              id: expense.id,
                              tanggal: tanggal,
                              namaPengeluaran: nama,
                              kategori: kategori,
                              total: amount,
                            );

                            if (!pageContext.mounted ||
                                !dialogContext.mounted) {
                              return;
                            }

                            Navigator.pop(dialogContext);

                            ScaffoldMessenger.of(pageContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Pengeluaran berhasil diperbarui',
                                ),
                              ),
                            );
                          } catch (e) {
                            if (!pageContext.mounted ||
                                !dialogContext.mounted) {
                              return;
                            }

                            setDialogState(() {
                              saving = false;
                            });

                            ScaffoldMessenger.of(pageContext).showSnackBar(
                              SnackBar(content: Text(describeError(e))),
                            );
                          }
                        },
                  child: Text(saving ? 'Menyimpan...' : 'Simpan perubahan'),
                ),
              ],
            );
          },
        ),
      );
    } finally {
      await Future<void>.delayed(const Duration(milliseconds: 300));

      namaPengeluaran.dispose();
      nominal.dispose();
    }
  }

  // HAPUS PENGELUARAN
  Future<void> _delete(Txn t) async {
    try {
      await context.read<FinanceProvider>().hapusPengeluaran(t.id);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(describeError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();

    var list = fin.transactions;

    if (_filter == 'Penjualan') {
      list = list.where((t) => t.isIncome).toList();
    } else if (_filter == 'Pengeluaran') {
      list = list.where((t) => !t.isIncome).toList();
    }

    if (_search.trim().isNotEmpty) {
      final k = _search.toLowerCase();

      list = list
          .where(
            (t) =>
                t.title.toLowerCase().contains(k) ||
                t.subtitle.toLowerCase().contains(k),
          )
          .toList();
    }

    // Kelompokkan transaksi berdasarkan tanggal.
    final grouped = <String, List<Txn>>{};

    for (final t in list) {
      grouped.putIfAbsent(formatDate(t.date), () => []).add(t);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<FinanceProvider>().loadAll();
            },
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              onChanged: (v) {
                setState(() => _search = v);
              },
              decoration: const InputDecoration(
                hintText: 'Cari transaksi...',
                hintStyle: TextStyle(color: AppColors.abu, fontSize: 12),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.coklatSusu,
                ),
              ),
            ),
          ),

          SizedBox(
            height: 42,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                for (final f in const ['Semua', 'Penjualan', 'Pengeluaran'])
                  _FilterChip(
                    title: f,
                    selected: _filter == f,
                    onTap: () {
                      setState(() => _filter = f);
                    },
                  ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          if (fin.isLoading && fin.transactions.isEmpty)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: AppColors.coklatSusu),
              ),
            )
          else if (fin.error != null && fin.transactions.isEmpty)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 50,
                        color: AppColors.coklatSusu,
                      ),
                      const SizedBox(height: 15),
                      Text(
                        fin.error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.coklatTua,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<FinanceProvider>().loadAll();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: list.isEmpty
                  ? const _EmptyHistory()
                  : RefreshIndicator(
                      onRefresh: () {
                        return context.read<FinanceProvider>().loadAll();
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        children: [
                          for (final g in grouped.entries) ...[
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 12,
                                bottom: 8,
                              ),
                              child: Text(
                                g.key,
                                style: const TextStyle(
                                  color: AppColors.abu,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            for (final t in g.value)
                              if (t.isIncome)
                                TxnCard(key: ValueKey('s-${t.id}'), txn: t)
                              else
                                Dismissible(
                                  key: ValueKey('e-${t.id}'),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 20),
                                    decoration: BoxDecoration(
                                      color: AppColors.merahBg,
                                      borderRadius: BorderRadius.circular(17),
                                    ),
                                    child: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppColors.merah,
                                    ),
                                  ),
                                  confirmDismiss: (_) => _confirmDelete(),
                                  onDismissed: (_) => _delete(t),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(17),
                                    onTap: () => _editExpense(t),
                                    child: TxnCard(txn: t),
                                  ),
                                ),
                          ],
                        ],
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.coklatTua : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.coklatTua : AppColors.garis,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.coklatTua,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 52,
              color: AppColors.coklatSusu,
            ),
            SizedBox(height: 15),
            Text(
              'Belum ada transaksi',
              style: TextStyle(
                color: AppColors.coklatTua,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Transaksi penjualan dan pengeluaran\nakan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.abu, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
