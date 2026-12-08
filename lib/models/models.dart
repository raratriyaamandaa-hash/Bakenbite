double parseNum(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '') ?? 0;
}

int parseInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? 0;
}

DateTime parseDate(dynamic v) {
  final s = v?.toString() ?? '';
  try {
    return DateTime.parse(s.length >= 10 ? s.substring(0, 10) : s);
  } catch (_) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }
}

class ExpenseCategory {
  static const bahanBaku = 'Bahan baku';
  static const kemasan = 'Kemasan';
  static const ongkir = 'Ongkos kirim';
  static const operasional = 'Listrik & operasional';
  static const lainnya = 'Lainnya';

  static const all = [bahanBaku, kemasan, ongkir, operasional, lainnya];
}

class Produk {
  final int id;
  final String nama;
  final double harga;

  const Produk({required this.id, required this.nama, required this.harga});

  factory Produk.fromJson(Map<String, dynamic> j) => Produk(
        id: parseInt(j['id_produk']),
        nama: (j['nama_produk'] ?? '').toString(),
        harga: parseNum(j['harga']),
      );
}

class SaleItem {
  final int produkId;
  final String nama;
  final int jumlah;
  final double hargaSatuan;
  final double subtotal;

  const SaleItem({
    required this.produkId,
    required this.nama,
    required this.jumlah,
    required this.hargaSatuan,
    required this.subtotal,
  });

  factory SaleItem.fromJson(Map<String, dynamic> j) {
    final p = j['produk'];
    final nama = p is Map ? (p['nama_produk'] ?? '-').toString() : '-';
    return SaleItem(
      produkId: parseInt(j['id_produk']),
      nama: nama,
      jumlah: parseInt(j['jumlah']),
      hargaSatuan: parseNum(j['harga_satuan']),
      subtotal: parseNum(j['subtotal']),
    );
  }
}

class Sale {
  final int id;
  final DateTime tanggal;
  final String pelanggan;
  final double total;
  final List<SaleItem> items;

  const Sale({
    required this.id,
    required this.tanggal,
    required this.pelanggan,
    required this.total,
    required this.items,
  });

  factory Sale.fromJson(Map<String, dynamic> j) {
    final raw = j['detail_penjualan'];
    final items = <SaleItem>[];
    if (raw is List) {
      for (final it in raw) {
        if (it is Map) {
          items.add(SaleItem.fromJson(Map<String, dynamic>.from(it)));
        }
      }
    }
    return Sale(
      id: parseInt(j['id_penjualan']),
      tanggal: parseDate(j['tanggal_penjualan']),
      pelanggan: (j['nama_pelanggan'] ?? '').toString(),
      total: parseNum(j['total_harga']),
      items: items,
    );
  }

  /// Contoh: "Dubai Chewy Cookie x5, Brownies Bite x2"
  String get ringkasanProduk {
    if (items.isEmpty) return 'Penjualan';
    return items.map((i) => '${i.nama} x${i.jumlah}').join(', ');
  }
}

class Expense {
  final int id;
  final DateTime tanggal;
  final String kategori;
  final double total;

  const Expense({
    required this.id,
    required this.tanggal,
    required this.kategori,
    required this.total,
  });

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
        id: parseInt(j['id_pengeluaran']),
        tanggal: parseDate(j['tanggal_pengeluaran']),
        kategori: (j['kategori'] ?? 'Lainnya').toString(),
        total: parseNum(j['total_jumlah']),
      );
}

/// Satu baris produk yang dipilih saat mencatat penjualan.
class SaleLineInput {
  final int produkId;
  final int jumlah;
  final double harga;

  const SaleLineInput({
    required this.produkId,
    required this.jumlah,
    required this.harga,
  });

  double get subtotal => harga * jumlah;
}

/// Gabungan penjualan + pengeluaran untuk daftar "Transaksi".
class Txn {
  final bool isIncome;
  final int id;
  final DateTime date;
  final String title;
  final String subtitle;
  final double amount;

  const Txn({
    required this.isIncome,
    required this.id,
    required this.date,
    required this.title,
    required this.subtitle,
    required this.amount,
  });
}
