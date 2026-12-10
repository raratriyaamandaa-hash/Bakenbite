import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/finance_provider.dart';
import '../services/report_data.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'login_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();
    final now = DateTime.now();
    final today = dateOnly(now);

    final month = rangeFor(ReportPeriod.bulanan, now);
    // Ringkasan pemasukan dan pengeluaran bulan berjalan.
    final income = fin.sumSales(month.start, month.end);
    final expense = fin.sumExpenses(month.start, month.end);

    // Saldo keseluruhan sejak awal usaha.

    final totalIncome = fin.sales
        .where((sale) => sale.sudahDibayar)
        .fold<double>(0, (sum, sale) => sum + sale.total);

    final totalExpense = fin.expenses.fold<double>(
      0,
      (sum, item) => sum + item.total,
    );

    final balance = totalIncome - totalExpense;
    final recent = fin.transactions.take(5).toList();

    // Penjualan 7 hari terakhir
    final daily = List.generate(7, (i) {
      final day = DateTime(today.year, today.month, today.day - (6 - i));
      return _DailySale(day: day, income: fin.sumSales(day, day));
    });
    final maxVal = daily.fold<double>(1, (m, d) => d.income > m ? d.income : m);

    return RefreshIndicator(
      onRefresh: () => context.read<FinanceProvider>().loadAll(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // ===== HEADER =====
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              decoration: const BoxDecoration(
                color: AppColors.coklatTua,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selamat datang',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        SizedBox(height: 5),
                        Text(
                          "Bake N' Bite",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Dashboard Admin',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: IconButton(
                      tooltip: 'Keluar',
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ===== TOTAL BALANCE =====
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sisa Uang Usaha',
                        style: TextStyle(color: AppColors.abu, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatRupiah(balance),
                        style: const TextStyle(
                          color: AppColors.coklatTua,
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.pinkLembut.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Periode ${_months[now.month - 1]} ${now.year}',
                          style: const TextStyle(
                            color: AppColors.coklatTua,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // ===== PENJUALAN & PENGELUARAN =====
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Penjualan',
                        value: income,
                        icon: Icons.trending_up_rounded,
                        background: AppColors.hijauBg,
                        iconColor: AppColors.hijau,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Pengeluaran',
                        value: expense,
                        icon: Icons.receipt_long_rounded,
                        background: AppColors.merahBg,
                        iconColor: AppColors.coklatSusu,
                      ),
                    ),
                  ],
                ),

                if (fin.isLoading) ...[
                  const SizedBox(height: 10),
                  const Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ],

                if (fin.error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    fin.error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 11,
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // ===== STATISTIK =====
                const Text(
                  'Statistik',
                  style: TextStyle(
                    color: AppColors.coklatTua,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Aktivitas penjualan 7 hari terakhir',
                  style: TextStyle(color: AppColors.abu, fontSize: 12),
                ),
                const SizedBox(height: 14),
                Container(
                  height: 190,
                  padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: daily.map((item) {
                      final h = (item.income / maxVal) * 120;
                      final isToday = sameDay(item.day, today);

                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                height: h < 5 ? 5 : h,
                                decoration: BoxDecoration(
                                  color: isToday
                                      ? AppColors.coklatSusu
                                      : AppColors.pinkLembut,
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                formatDateShort(item.day),
                                style: const TextStyle(
                                  color: AppColors.abu,
                                  fontSize: 9,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 24),

                // ===== TRANSAKSI TERBARU =====
                const Text(
                  'Transaksi Terbaru',
                  style: TextStyle(
                    color: AppColors.coklatTua,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                if (recent.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 40,
                          color: AppColors.coklatSusu,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Belum ada transaksi',
                          style: TextStyle(
                            color: AppColors.coklatTua,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Transaksi terbaru akan muncul di sini.',
                          style: TextStyle(color: AppColors.abu, fontSize: 11),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  ...recent.map((t) => TxnCard(txn: t)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _DailySale {
  final DateTime day;
  final double income;

  const _DailySale({required this.day, required this.income});
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final double value;
  final IconData icon;
  final Color background;
  final Color iconColor;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.background,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: iconColor, size: 19),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: AppColors.abu, fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            formatRupiah(value),
            style: const TextStyle(
              color: AppColors.coklatTua,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu satu transaksi (dipakai di Dashboard dan Riwayat).
class TxnCard extends StatelessWidget {
  final Txn txn;

  const TxnCard({super.key, required this.txn});

  @override
  Widget build(BuildContext context) {
    final isIncome = txn.isIncome;
    final belumDibayar = isIncome && txn.sudahDibayar == false;

    final iconColor = belumDibayar
        ? AppColors.abu
        : isIncome
        ? AppColors.hijau
        : AppColors.coklatSusu;

    final iconBackground = belumDibayar
        ? AppColors.abu.withValues(alpha: 0.10)
        : isIncome
        ? AppColors.hijauBg
        : AppColors.merahBg;

    final amountColor = belumDibayar
        ? AppColors.abu
        : isIncome
        ? AppColors.hijau
        : AppColors.coklatTua;
    final amountPrefix = !isIncome ? '-' : (belumDibayar ? '' : '+');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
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
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              isIncome
                  ? Icons.shopping_bag_outlined
                  : Icons.receipt_long_outlined,
              color: iconColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  txn.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.coklatTua,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${txn.subtitle} • ${formatDate(txn.date)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.abu, fontSize: 10),
                ),

                if (belumDibayar) ...[
                  const SizedBox(height: 4),
                  const Text(
                    'Belum dibayar',
                    style: TextStyle(
                      color: AppColors.abu,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$amountPrefix${formatRupiah(txn.amount)}',
            style: TextStyle(
              color: amountColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
