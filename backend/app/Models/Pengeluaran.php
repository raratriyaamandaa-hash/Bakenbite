<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Pengeluaran extends Model
{
    protected $table = 'pengeluaran';

    protected $primaryKey = 'id_pengeluaran';

    public $timestamps = false;

    protected $fillable = [
        'id_penjualan',
        'kategori',
        'tanggal_pengeluaran',
        'total_jumlah',
    ];

    public function penjualan()
    {
        return $this->belongsTo(
            Penjualan::class,
            'id_penjualan',
            'id_penjualan'
        );
    }
}
