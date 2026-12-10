CARA PASANG (urut):

1) BACKEND (Laragon)
   - Salin isi folder "bakenbite-backend" ke proyek bakenbite-backend kamu (timpa file yang sama).
   - Jalankan di folder backend:
       php artisan migrate
       php artisan db:seed
     (db:seed membuat produk contoh, akun pelanggan demo, 3 pesanan contoh,
      dan mengembalikan password admin ke admin123)
   - Jalankan server:  php artisan serve --host=0.0.0.0 --port=8000

2) APLIKASI FLUTTER
   - Salin isi folder "bake_n_bite" ke proyek bake_n_bite kamu (timpa file yang sama).
   - Cek alamat server di lib/services/api_service.dart (IP laptop untuk HP Android).
   - Ganti nomor WhatsApp toko di lib/config.dart.
   - flutter pub get
   - flutter run

AKUN DEMO
   Admin     : admin / admin123   (lewat Akun > "Masuk sebagai admin")
   Pelanggan : 081234567890 / rara123  (atau daftar akun baru)
