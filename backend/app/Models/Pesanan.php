<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Pesanan extends Model
{
    public const STATUS = ['menunggu', 'dibuat', 'siap', 'selesai', 'ditolak'];

    protected $table = 'pesanan';

    protected $primaryKey = 'id_pesanan';

    protected $fillable = [
        'id_pelanggan',
        'id_penjualan',
        'nama_pemesan',
        'no_wa',
        'pengambilan',
        'alamat',
        'jadwal',
        'metode_bayar',
        'status',
        'sudah_dibayar',
        'subtotal',
        'ongkir',
        'total',
        'catatan',
    ];

    protected $casts = [
        'sudah_dibayar' => 'boolean',
    ];

    public function items()
    {
        return $this->hasMany(PesananItem::class, 'id_pesanan', 'id_pesanan');
    }

    public function pelanggan()
    {
        return $this->belongsTo(Pelanggan::class, 'id_pelanggan', 'id_pelanggan');
    }
}
