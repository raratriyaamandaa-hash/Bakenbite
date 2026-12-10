
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('pengeluaran', function (Blueprint $table) {
            $table->dropForeign(['id_penjualan']);
        });

        Schema::table('pengeluaran', function (Blueprint $table) {
            $table->unsignedBigInteger('id_penjualan')->nullable()->change();

            $table->foreign('id_penjualan')
                ->references('id_penjualan')
                ->on('penjualan')
                ->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('pengeluaran', function (Blueprint $table) {
            $table->dropForeign(['id_penjualan']);
        });

        Schema::table('pengeluaran', function (Blueprint $table) {
            $table->unsignedBigInteger('id_penjualan')->nullable(false)->change();

            $table->foreign('id_penjualan')
                ->references('id_penjualan')
                ->on('penjualan')
                ->cascadeOnDelete();
        });
    }
};
