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
  final String kategori;
  final String? deskripsi;
  final bool tersedia;
  final int terjual;

  const Produk({
    required this.id,
    required this.nama,
    required this.harga,
    this.kategori = '',
    this.deskripsi,
    this.tersedia = true,
    this.terjual = 0,
  });

  factory Produk.fromJson(Map<String, dynamic> j) => Produk(
    id: parseInt(j['id_produk']),
    nama: (j['nama_produk'] ?? '').toString(),
    harga: parseNum(j['harga']),
    kategori: (j['kategori'] ?? '').toString(),
    deskripsi: j['deskripsi']?.toString(),
    tersedia:
        j['tersedia'] == true || j['tersedia'] == 1 || j['tersedia'] == '1',
    terjual: parseInt(j['terjual']),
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
  final bool sudahDibayar;

  const Sale({
    required this.id,
    required this.tanggal,
    required this.pelanggan,
    required this.total,
    required this.items,
    required this.sudahDibayar,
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

    final pesanan = j['pesanan'];
    final sudahDibayar = pesanan is Map
        ? pesanan['sudah_dibayar'] == true ||
              pesanan['sudah_dibayar'] == 1 ||
              pesanan['sudah_dibayar'] == '1'
        : false;
    return Sale(
      id: parseInt(j['id_penjualan']),
      tanggal: parseDate(j['tanggal_penjualan']),
      pelanggan: (j['nama_pelanggan'] ?? '').toString(),
      total: parseNum(j['total_harga']),
      items: items,
      sudahDibayar: sudahDibayar,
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
  final String namaPengeluaran;
  final String kategori;
  final double total;

  const Expense({
    required this.id,
    required this.tanggal,
    required this.namaPengeluaran,
    required this.kategori,
    required this.total,
  });

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
    id: parseInt(j['id_pengeluaran']),
    tanggal: parseDate(j['tanggal_pengeluaran']),
    namaPengeluaran: (j['nama_pengeluaran'] ?? 'Pengeluaran').toString(),
    kategori: (j['kategori'] ?? 'Lainnya').toString(),
    total: parseNum(j['total_jumlah']),
  );
}

/// Gabungan penjualan + pengeluaran untuk daftar "Transaksi".

class Txn {
  final bool isIncome;
  final bool? sudahDibayar;
  final int id;
  final DateTime date;
  final String title;
  final String subtitle;
  final double amount;

  const Txn({
    required this.isIncome,
    this.sudahDibayar,
    required this.id,
    required this.date,
    required this.title,
    required this.subtitle,
    required this.amount,
  });
}

class PesananItem {
  final int id;
  final int produkId;
  final String namaProduk;
  final int jumlah;
  final double hargaSatuan;
  final double subtotal;
  final String? catatan;

  const PesananItem({
    required this.id,
    required this.produkId,
    required this.namaProduk,
    required this.jumlah,
    required this.hargaSatuan,
    required this.subtotal,
    this.catatan,
  });

  factory PesananItem.fromJson(Map<String, dynamic> j) {
    return PesananItem(
      id: parseInt(j['id_item']),
      produkId: parseInt(j['id_produk']),
      namaProduk: (j['nama_produk'] ?? '-').toString(),
      jumlah: parseInt(j['jumlah']),
      hargaSatuan: parseNum(j['harga_satuan']),
      subtotal: parseNum(j['subtotal']),
      catatan: j['catatan']?.toString(),
    );
  }
}

class Pesanan {
  final int id;
  final String namaPemesan;
  final String noWa;
  final String pengambilan;
  final String? alamat;
  final DateTime? jadwal;
  final String metodeBayar;
  final String status;
  final bool sudahDibayar;
  final double subtotal;
  final double? ongkir;
  final double? total;
  final String? catatan;
  final List<PesananItem> items;

  const Pesanan({
    required this.id,
    required this.namaPemesan,
    required this.noWa,
    required this.pengambilan,
    this.alamat,
    this.jadwal,
    required this.metodeBayar,
    required this.status,
    required this.sudahDibayar,
    required this.subtotal,
    this.ongkir,
    this.total,
    this.catatan,
    required this.items,
  });

  factory Pesanan.fromJson(Map<String, dynamic> j) {
    final rawItems = j['items'];
    final items = <PesananItem>[];

    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          items.add(PesananItem.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return Pesanan(
      id: parseInt(j['id_pesanan']),
      namaPemesan: (j['nama_pemesan'] ?? '').toString(),
      noWa: (j['no_wa'] ?? '').toString(),
      pengambilan: (j['pengambilan'] ?? '').toString(),
      alamat: j['alamat']?.toString(),
      jadwal: DateTime.tryParse(j['jadwal']?.toString() ?? ''),
      metodeBayar: (j['metode_bayar'] ?? '').toString(),
      status: (j['status'] ?? 'menunggu').toString(),
      sudahDibayar:
          j['sudah_dibayar'] == true ||
          j['sudah_dibayar'] == 1 ||
          j['sudah_dibayar'] == '1',
      subtotal: parseNum(j['subtotal']),
      ongkir: j['ongkir'] == null ? null : parseNum(j['ongkir']),
      total: j['total'] == null ? null : parseNum(j['total']),
      catatan: j['catatan']?.toString(),
      items: items,
    );
  }
}
