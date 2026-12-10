import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/finance_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'checkout_screen.dart';
import 'customer_orders_screen.dart';
import 'customer_profile_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final Map<int, int> _cart = {};

  int get _totalItems => _cart.values.fold(0, (total, qty) => total + qty);

  double _totalHarga(List<Produk> produk) {
    double total = 0;
    for (final p in produk) {
      total += p.harga * (_cart[p.id] ?? 0);
    }
    return total;
  }

  void _tambah(Produk produk) {
    setState(() {
      _cart[produk.id] = (_cart[produk.id] ?? 0) + 1;
    });
  }

  void _kurang(Produk produk) {
    setState(() {
      final jumlah = _cart[produk.id] ?? 0;

      if (jumlah <= 1) {
        _cart.remove(produk.id);
      } else {
        _cart[produk.id] = jumlah - 1;
      }
    });
  }

  Future<void> _bukaKeranjang(List<Produk> produk) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.putih,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final produkKeranjang = produk
                .where((p) => (_cart[p.id] ?? 0) > 0)
                .toList();

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Keranjang Belanja',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.coklatTua,
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (produkKeranjang.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: Text('Keranjang masih kosong')),
                      )
                    else
                      ...produkKeranjang.map((p) {
                        final jumlah = _cart[p.id] ?? 0;

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            p.nama,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${formatRupiah(p.harga)} x $jumlah'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () {
                                  setModalState(() {
                                    if (jumlah <= 1) {
                                      _cart.remove(p.id);
                                    } else {
                                      _cart[p.id] = jumlah - 1;
                                    }
                                  });
                                  setState(() {});
                                },
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('$jumlah'),
                              IconButton(
                                onPressed: () {
                                  setModalState(() {
                                    _cart[p.id] = jumlah + 1;
                                  });
                                  setState(() {});
                                },
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        );
                      }),

                    const Divider(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          formatRupiah(_totalHarga(produk)),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.coklatTua,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: produkKeranjang.isEmpty
                            ? null
                            : () async {
                                Navigator.pop(context);

                                final berhasil = await Navigator.push<bool>(
                                  this.context,
                                  MaterialPageRoute(
                                    builder: (context) => CheckoutScreen(
                                      produk: produk,
                                      cart: Map<int, int>.from(_cart),
                                    ),
                                  ),
                                );

                                if (berhasil == true && mounted) {
                                  setState(() {
                                    _cart.clear();
                                  });
                                }
                              },
                        child: const Text('Lanjutkan'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String? _gambarProduk(String nama) {
    final n = nama.toLowerCase();

    if (n.contains('dubai')) {
      return 'lib/assets/dubaichewycookie.png';
    }
    if (n.contains('brown')) {
      return 'lib/assets/brownis.png';
    }
    if (n.contains('pistachio')) {
      return 'lib/assets/Bake n Bite Pistachio Chocolate Delights.png';
    }
    return null;
  }

  Widget _fotoProduk(Produk produk) {
    final gambar = _gambarProduk(produk.nama);

    return Container(
      height: 125,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: gambar == null
          ? const Icon(
              Icons.cookie_outlined,
              size: 48,
              color: AppColors.coklatSusu,
            )
          : Image.asset(
              gambar,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(
                Icons.cookie_outlined,
                size: 48,
                color: AppColors.coklatSusu,
              ),
            ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<FinanceProvider>().loadProduk();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FinanceProvider>(
      builder: (context, fin, _) {
        final produk = fin.produk;

        return Scaffold(
          backgroundColor: AppColors.cream,
          appBar: AppBar(
            backgroundColor: AppColors.cream,
            elevation: 0,
            title: const Text(
              "Bake N' Bite",
              style: TextStyle(
                color: AppColors.coklatTua,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              // Riwayat pesanan pelanggan
              IconButton(
                tooltip: 'Pesanan Saya',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CustomerOrdersScreen(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.receipt_long,
                  color: AppColors.coklatTua,
                ),
              ),

              // Profil pelanggan
              IconButton(
                tooltip: 'Profil Saya',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CustomerProfileScreen(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.person_outline,
                  color: AppColors.coklatTua,
                ),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => fin.loadProduk(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
              children: [
                const Text(
                  'Halo, selamat datang!',
                  style: TextStyle(color: AppColors.abu),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Mau pesan apa hari ini?',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppColors.coklatTua,
                  ),
                ),
                const SizedBox(height: 22),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.coklatTua,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SPECIAL FOR YOU',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Nikmati camilan favoritmu!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "Freshly made with love by Bake N' Bite.",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),
                const Text(
                  'Semua Menu',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.coklatTua,
                  ),
                ),
                const SizedBox(height: 13),

                if (fin.isLoading && produk.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(35),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (fin.error != null && produk.isEmpty)
                  Column(
                    children: [
                      Text(fin.error!),
                      TextButton(
                        onPressed: () => fin.loadProduk(),
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  )
                else if (produk.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child: Text(
                      'Belum ada produk tersedia.',
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: produk.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 13,
                          mainAxisSpacing: 13,
                          childAspectRatio: 0.68,
                        ),
                    itemBuilder: (context, index) {
                      final p = produk[index];
                      final jumlah = _cart[p.id] ?? 0;

                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _fotoProduk(p)),
                            const SizedBox(height: 9),
                            Text(
                              p.nama,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.coklatTua,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              formatRupiah(p.harga),
                              style: const TextStyle(
                                color: AppColors.coklatSusu,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                if (jumlah > 0)
                                  IconButton(
                                    onPressed: () => _kurang(p),
                                    icon: const Icon(Icons.remove_circle),
                                    color: AppColors.coklatTua,
                                    constraints: const BoxConstraints(),
                                    padding: EdgeInsets.zero,
                                  ),
                                const Spacer(),
                                if (jumlah > 0) Text('$jumlah'),
                                const SizedBox(width: 7),
                                IconButton(
                                  onPressed: () => _tambah(p),
                                  icon: const Icon(Icons.add_circle),
                                  color: AppColors.coklatTua,
                                  constraints: const BoxConstraints(),
                                  padding: EdgeInsets.zero,
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          bottomNavigationBar: _totalItems == 0
              ? null
              : SafeArea(
                  child: InkWell(
                    onTap: () => _bukaKeranjang(produk),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.coklatTua,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$_totalItems item',
                                  style: const TextStyle(color: Colors.white70),
                                ),
                                Text(
                                  formatRupiah(_totalHarga(produk)),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Text(
                            'Keranjang',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(Icons.arrow_forward, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
