<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Produk extends Model
{
    protected $table = 'produk';

    protected $primaryKey = 'id_produk';

    public $timestamps = false;

    protected $fillable = [
        'nama_produk',
        'harga',
        'kategori',
        'deskripsi',
        'tersedia',
    ];

    protected $casts = [
        'harga' => 'decimal:2',
        'tersedia' => 'boolean',
    ];

    public function detailPenjualan()
    {
        return $this->hasMany(
            DetailPenjualan::class,
            'id_produk',
            'id_produk'
        );
    }
}
