<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Penjualan extends Model
{
    protected $table = 'penjualan';

    protected $primaryKey = 'id_penjualan';

    public $timestamps = false;

    protected $fillable = [
        'tanggal_penjualan',
        'nama_pelanggan',
        'total_harga',
    ];

    public function detailPenjualan()
    {
        return $this->hasMany(
            DetailPenjualan::class,
            'id_penjualan',
            'id_penjualan'
        );
    }

    public function pengeluaran()
    {
        return $this->hasMany(
            Pengeluaran::class,
            'id_penjualan',
            'id_penjualan'
        );
    }

    public function pesanan()
    {
        return $this->hasOne(
            Pesanan::class,
            'id_penjualan',
            'id_penjualan'
        );
    }
}
