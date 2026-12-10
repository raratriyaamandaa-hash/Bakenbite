<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pesanan', function (Blueprint $table) {
            $table->id('id_pesanan');

            $table->foreignId('id_pelanggan')
                ->constrained('pelanggan', 'id_pelanggan')
                ->cascadeOnDelete();

            // Terisi saat pesanan selesai dan masuk ke laporan penjualan.
            $table->unsignedBigInteger('id_penjualan')->nullable();

            $table->string('nama_pemesan');
            $table->string('no_wa');
            $table->string('pengambilan');            // diantar | ambil
            $table->text('alamat')->nullable();
            $table->dateTime('jadwal');
            $table->string('metode_bayar');           // qris | transfer | tunai
            $table->string('status')->default('menunggu'); // menunggu | dibuat | siap | selesai | ditolak
            $table->boolean('sudah_dibayar')->default(false);
            $table->decimal('subtotal', 12, 2);
            $table->decimal('ongkir', 12, 2)->nullable();
            $table->decimal('total', 12, 2)->nullable();
            $table->text('catatan')->nullable();
            $table->timestamps();
        });

        Schema::create('pesanan_item', function (Blueprint $table) {
            $table->id('id_item');

            $table->foreignId('id_pesanan')
                ->constrained('pesanan', 'id_pesanan')
                ->cascadeOnDelete();

            $table->unsignedBigInteger('id_produk');
            $table->string('nama_produk');
            $table->integer('jumlah');
            $table->decimal('harga_satuan', 12, 2);
            $table->decimal('subtotal', 12, 2);
            $table->string('catatan')->nullable();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pesanan_item');
        Schema::dropIfExists('pesanan');
    }
};
