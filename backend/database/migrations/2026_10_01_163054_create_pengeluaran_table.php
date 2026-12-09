<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pengeluaran', function (Blueprint $table) {
            $table->id('id_pengeluaran');

            $table->foreignId('id_penjualan')
                ->constrained('penjualan', 'id_penjualan')
                ->cascadeOnDelete();

            $table->string('kategori');
            $table->date('tanggal_pengeluaran');
            $table->decimal('total_jumlah', 12, 2);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pengeluaran');
    }
};
