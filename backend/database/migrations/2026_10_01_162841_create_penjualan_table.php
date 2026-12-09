<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('penjualan', function (Blueprint $table) {
            $table->id('id_penjualan');
            $table->date('tanggal_penjualan');
            $table->string('nama_pelanggan');
            $table->decimal('total_harga', 12, 2);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('penjualan');
    }
};
