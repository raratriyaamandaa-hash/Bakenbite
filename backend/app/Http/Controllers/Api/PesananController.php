<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Pesanan;
use App\Models\Produk;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/** Pesanan dari sisi PELANGGAN: membuat dan melihat pesanan miliknya sendiri. */
class PesananController extends Controller
{
    public function index(Request $request)
    {
        return response()->json(
            Pesanan::with('items')
                ->where('id_pelanggan', $request->user()->id_pelanggan)
                ->orderByDesc('id_pesanan')
                ->get()
        );
    }

    public function show(Request $request, Pesanan $pesanan)
    {
        abort_if(
            $pesanan->id_pelanggan !== $request->user()->id_pelanggan,
            404,
            'Pesanan tidak ditemukan'
        );

        return response()->json($pesanan->load('items'));
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'nama_pemesan' => 'required|string|max:100',
            'no_wa' => 'required|string|max:20',
            'pengambilan' => 'required|in:diantar,ambil',
            'alamat' => 'required_if:pengambilan,diantar|nullable|string',
            'jadwal' => 'required|date',
            'metode_bayar' => 'required|in:qris,transfer,tunai',
            'catatan' => 'nullable|string',
            'items' => 'required|array|min:1',
            'items.*.id_produk' => 'required|integer|exists:produk,id_produk',
            'items.*.jumlah' => 'required|integer|min:1|max:100',
            'items.*.catatan' => 'nullable|string|max:255',
        ], [
            'alamat.required_if' => 'Alamat pengantaran wajib diisi.',
            'items.required' => 'Keranjang masih kosong.',
        ]);

        $pesanan = DB::transaction(function () use ($validated, $request) {
            $baris = [];
            $subtotal = 0;

            foreach ($validated['items'] as $item) {
                $produk = Produk::findOrFail($item['id_produk']);

                if (! $produk->tersedia) {
                    throw ValidationException::withMessages([
                        'items' => $produk->nama_produk . ' sedang habis.',
                    ]);
                }

                // Harga selalu diambil dari database, bukan dari aplikasi.
                $sub = $produk->harga * $item['jumlah'];
                $subtotal += $sub;

                $baris[] = [
                    'id_produk' => $produk->id_produk,
                    'nama_produk' => $produk->nama_produk,
                    'jumlah' => $item['jumlah'],
                    'harga_satuan' => $produk->harga,
                    'subtotal' => $sub,
                    'catatan' => $item['catatan'] ?? null,
                ];
            }

           $ongkir = $validated['pengambilan'] === 'diantar' ? null : 0;

            $pesanan = Pesanan::create([
                'id_pelanggan' => $request->user()->id_pelanggan,
                'nama_pemesan' => $validated['nama_pemesan'],
                'no_wa' => $validated['no_wa'],
                'pengambilan' => $validated['pengambilan'],
                'alamat' => $validated['pengambilan'] === 'diantar' ? $validated['alamat'] : null,
                'jadwal' => $validated['jadwal'],
                'metode_bayar' => $validated['metode_bayar'],
                'status' => 'menunggu',
                'sudah_dibayar' => false,
                'subtotal' => $subtotal,
                'ongkir' => $ongkir,
                'total' => $subtotal,
                'catatan' => $validated['catatan'] ?? null,
            ]);

            $pesanan->items()->createMany($baris);

            return $pesanan;
        });

        return response()->json([
            'message' => 'Pesanan berhasil dibuat',
            'data' => $pesanan->load('items'),
        ], 201);
    }
}
