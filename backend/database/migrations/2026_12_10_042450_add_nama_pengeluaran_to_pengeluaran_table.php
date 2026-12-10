
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('pengeluaran', function (Blueprint $table) {
            $table->string('nama_pengeluaran')->nullable()->after('id_penjualan');
        });

        // Pindahkan keterangan lama agar tidak hilang.
        DB::table('pengeluaran')->update([
            'nama_pengeluaran' => DB::raw('kategori'),
            'kategori' => 'Lainnya',
        ]);

        // Kolom nama_pengeluaran diwajibkan setelah data lama terisi.
        Schema::table('pengeluaran', function (Blueprint $table) {
            $table->string('nama_pengeluaran')->nullable(false)->change();
        });
    }

    public function down(): void
    {
        Schema::table('pengeluaran', function (Blueprint $table) {
            $table->dropColumn('nama_pengeluaran');
        });
    }
};
