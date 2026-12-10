import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/finance_provider.dart';
import '../theme/app_theme.dart';
import 'add_expense_screen.dart';
import 'add_sale_screen.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'produk_screen.dart';
import 'report_screen.dart';
import 'admin_orders_screen.dart';

/// Bingkai utama: 4 menu (Dashboard, Riwayat, Produk, Laporan)
/// dan tombol tambah untuk mencatat penjualan / pengeluaran / produk.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  final _screens = const [
    DashboardScreen(),
    HistoryScreen(),
    AdminOrdersScreen(),
    ProdukScreen(),
    ReportScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FinanceProvider>().loadAll();
    });
  }

  Future<void> _openAddSheet() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        decoration: const BoxDecoration(
          color: AppColors.putih,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.garis,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.hijauBg,
                child: Icon(Icons.add_shopping_cart, color: AppColors.hijau),
              ),
              title: const Text('Catat penjualan'),
              subtitle: const Text('Pilih produk dan jumlah, total otomatis'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddSaleScreen()),
                );
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.merahBg,
                child: Icon(Icons.receipt_long, color: AppColors.merah),
              ),
              title: const Text('Catat pengeluaran / modal'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                );
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.cream,
                child: Icon(Icons.cookie_outlined, color: AppColors.coklatTua),
              ),
              title: const Text('Tambah produk'),
              onTap: () {
                Navigator.pop(ctx);
                showProdukForm(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _index, children: _screens),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.coklatTua,
        onPressed: _openAddSheet,
        child: const Icon(Icons.add, color: AppColors.putih),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            activeIcon: Icon(Icons.shopping_bag),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.cookie_outlined),
            activeIcon: Icon(Icons.cookie),
            label: 'Produk',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }
}
