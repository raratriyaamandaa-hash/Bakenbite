import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../services/auth_service.dart';
import 'customer_auth_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Produk> produk;
  final Map<int, int> cart;

  const CheckoutScreen({super.key, required this.produk, required this.cart});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _teleponController = TextEditingController();
  final _alamatController = TextEditingController();
  final _catatanController = TextEditingController();

  String _metodePengiriman = 'Diantar';
  String _metodePembayaran = 'QRIS';

  DateTime? _tanggalPesanan;
  TimeOfDay? _waktuPesanan;

  bool _ongkirDikonfirmasi = false;

  @override
  void initState() {
    super.initState();
    _periksaLogin();
  }

  Future<void> _periksaLogin() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final token = await AuthService.ambilToken();

      if (!mounted) return;

      if (token == null || token.isEmpty) {
        final berhasil = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => const CustomerAuthScreen()),
        );

        if (!mounted) return;

        if (berhasil != true) {
          Navigator.pop(context);
          return;
        }
      }

      final nama = await AuthService.ambilNama();

      if (!mounted) return;

      if (nama != null && nama.isNotEmpty) {
        _namaController.text = nama;
      }
    });
  }

  double get _totalHarga {
    double total = 0;

    for (final p in widget.produk) {
      final jumlah = widget.cart[p.id] ?? 0;
      total += p.harga * jumlah;
    }

    return total;
  }

  // Ongkir final belum dihitung otomatis.
  // Untuk pengantaran, admin perlu mengonfirmasi alamat pelanggan.
  double get _ongkir => 0;

  double get _totalPembayaran => _totalHarga + _ongkir;

  String get _statusOngkir {
    if (_metodePengiriman == 'Ambil di toko') {
      return 'Tidak ada biaya pengiriman';
    }

    if (_ongkirDikonfirmasi) {
      return 'Ongkir dikonfirmasi admin';
    }

    return 'Menunggu konfirmasi admin';
  }

  @override
  void dispose() {
    _namaController.dispose();
    _teleponController.dispose();
    _alamatController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();

    final tanggal = await showDatePicker(
      context: context,
      initialDate: _tanggalPesanan ?? sekarang,
      firstDate: DateTime(sekarang.year, sekarang.month, sekarang.day),
      lastDate: sekarang.add(const Duration(days: 90)),
      helpText: 'Pilih tanggal pesanan',
    );

    if (tanggal != null) {
      setState(() {
        _tanggalPesanan = tanggal;
      });
    }
  }

  Future<void> _pilihWaktu() async {
    final waktu = await showTimePicker(
      context: context,
      initialTime: _waktuPesanan ?? TimeOfDay.now(),
      helpText: 'Pilih waktu pesanan',
    );

    if (waktu != null) {
      setState(() {
        _waktuPesanan = waktu;
      });
    }
  }

  String _formatTanggal(DateTime tanggal) {
    const bulan = [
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

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  void _buatPesanan() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_tanggalPesanan == null || _waktuPesanan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih tanggal dan waktu pesanan.'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _metodePengiriman == 'Diantar'
              ? 'Data checkout berhasil divalidasi. Ongkir menunggu konfirmasi admin.'
              : 'Data checkout berhasil divalidasi.',
        ),
      ),
    );
  }

  Widget _judulBagian(String judul) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        judul,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.coklatTua,
        ),
      ),
    );
  }

  Widget _ringkasanBaris(String judul, String nilai, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              judul,
              style: TextStyle(
                fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            nilai,
            style: TextStyle(
              fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
              color: tebal ? AppColors.coklatTua : null,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final produkPesanan = widget.produk
        .where((p) => (widget.cart[p.id] ?? 0) > 0)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress checkout
              Row(
                children: [
                  _langkah('Keranjang', true),
                  const Expanded(child: Divider()),
                  _langkah('Checkout', true),
                  const Expanded(child: Divider()),
                  _langkah('Selesai', false),
                ],
              ),

              const SizedBox(height: 28),

              // Data pelanggan
              _judulBagian('Data Pemesan'),

              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama lengkap',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama lengkap wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _teleponController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor WhatsApp',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nomor WhatsApp wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 28),

              // Metode pengiriman
              _judulBagian('Metode Pengiriman'),

              Card(
                color: AppColors.putih,
                child: RadioGroup<String>(
                  groupValue: _metodePengiriman,
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      _metodePengiriman = value;
                      _ongkirDikonfirmasi = false;
                    });
                  },
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        value: 'Diantar',
                        title: const Text('Diantar'),
                        subtitle: const Text(
                          'Pesanan dikirim ke alamat pelanggan',
                        ),
                        secondary: const Icon(Icons.delivery_dining),
                        activeColor: AppColors.coklatTua,
                      ),
                      const Divider(height: 1),
                      RadioListTile<String>(
                        value: 'Ambil di toko',
                        title: const Text('Ambil di toko'),
                        subtitle: const Text(
                          'Pelanggan mengambil pesanan langsung',
                        ),
                        secondary: const Icon(Icons.storefront_outlined),
                        activeColor: AppColors.coklatTua,
                      ),
                    ],
                  ),
                ),
              ),

              if (_metodePengiriman == 'Diantar') ...[
                const SizedBox(height: 16),

                TextFormField(
                  controller: _alamatController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Alamat pengiriman',
                    hintText: 'Masukkan alamat lengkap',
                    prefixIcon: Icon(Icons.location_on_outlined),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (_metodePengiriman == 'Diantar' &&
                        (value == null || value.trim().isEmpty)) {
                      return 'Alamat pengiriman wajib diisi';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.putih,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.coklatTua.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: AppColors.coklatTua),
                          SizedBox(width: 8),
                          Text(
                            'Informasi ongkir',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.coklatTua,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Pengantaran dalam radius maksimal 3 km '
                        'gratis ongkir. Untuk alamat di luar radius '
                        'tersebut, biaya pengiriman akan ditentukan '
                        'oleh admin berdasarkan alamat tujuan.',
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 28),

              // Tanggal dan waktu
              _judulBagian('Jadwal Pesanan'),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pilihTanggal,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        _tanggalPesanan == null
                            ? 'Pilih tanggal'
                            : _formatTanggal(_tanggalPesanan!),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pilihWaktu,
                      icon: const Icon(Icons.access_time),
                      label: Text(
                        _waktuPesanan == null
                            ? 'Pilih waktu'
                            : _waktuPesanan!.format(context),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Metode pembayaran
              _judulBagian('Metode Pembayaran'),

              Card(
                color: AppColors.putih,
                child: RadioGroup<String>(
                  groupValue: _metodePembayaran,
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      _metodePembayaran = value;
                    });
                  },
                  child: Column(
                    children: [
                      _pilihanPembayaran(
                        'QRIS',
                        'Bayar menggunakan QRIS',
                        Icons.qr_code,
                      ),
                      const Divider(height: 1),
                      _pilihanPembayaran(
                        'Transfer Bank',
                        'Transfer melalui rekening bank',
                        Icons.account_balance,
                      ),
                      const Divider(height: 1),
                      _pilihanPembayaran(
                        'Bayar di Tempat',
                        'Bayar saat pesanan diterima atau diambil',
                        Icons.payments_outlined,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Catatan
              _judulBagian('Catatan Pesanan'),

              TextFormField(
                controller: _catatanController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Tambahkan catatan (opsional)',
                  prefixIcon: Icon(Icons.notes),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 28),

              // Ringkasan pesanan
              _judulBagian('Ringkasan Pesanan'),

              Card(
                color: AppColors.putih,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ...produkPesanan.map((p) {
                        final jumlah = widget.cart[p.id] ?? 0;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${p.nama} x $jumlah',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(formatRupiah(p.harga * jumlah)),
                            ],
                          ),
                        );
                      }),

                      const Divider(),

                      _ringkasanBaris('Subtotal', formatRupiah(_totalHarga)),

                      _ringkasanBaris(
                        'Biaya pengiriman',
                        _metodePengiriman == 'Ambil di toko'
                            ? 'Rp0'
                            : 'Menunggu konfirmasi',
                      ),

                      if (_metodePengiriman == 'Diantar')
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _statusOngkir,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.coklatTua,
                            ),
                          ),
                        ),

                      const Divider(),

                      _ringkasanBaris(
                        'Total sementara',
                        formatRupiah(_totalPembayaran),
                        tebal: true,
                      ),

                      if (_metodePengiriman == 'Diantar')
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            'Total akhir akan diperbarui setelah '
                            'admin mengonfirmasi biaya pengiriman.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _buatPesanan,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Buat Pesanan'),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _langkah(String judul, bool aktif) {
    return Column(
      children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: aktif ? AppColors.coklatTua : Colors.grey.shade300,
          child: Icon(
            aktif ? Icons.check : Icons.circle_outlined,
            size: 15,
            color: aktif ? Colors.white : Colors.grey,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          judul,
          style: TextStyle(
            fontSize: 11,
            fontWeight: aktif ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _pilihanPembayaran(String nilai, String deskripsi, IconData ikon) {
    return RadioListTile<String>(
      value: nilai,
      activeColor: AppColors.coklatTua,
      secondary: Icon(ikon),
      title: Text(nilai),
      subtitle: Text(deskripsi),
    );
  }
}
