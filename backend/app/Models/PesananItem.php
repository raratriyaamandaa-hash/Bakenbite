<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PesananItem extends Model
{
    protected $table = 'pesanan_item';

    protected $primaryKey = 'id_item';

    public $timestamps = false;

    protected $fillable = [
        'id_pesanan',
        'id_produk',
        'nama_produk',
        'jumlah',
        'harga_satuan',
        'subtotal',
        'catatan',
    ];

    public function pesanan()
    {
        return $this->belongsTo(Pesanan::class, 'id_pesanan', 'id_pesanan');
    }
}
