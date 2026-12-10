<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Produk;
use Illuminate\Http\Request;

class ProdukController extends Controller
{
    // Menampilkan produk beserta jumlah yang sudah terjual.
    public function index()
    {
        return response()->json(
            Produk::withSum('detailPenjualan as terjual', 'jumlah')->get()
        );
    }

    // Menambahkan produk.
    public function store(Request $request)
    {
        $validated = $request->validate([
            'nama_produk' => 'required|string|max:255',
            'harga' => 'required|numeric|min:0',
            'kategori' => 'sometimes|string|max:100',
            'deskripsi' => 'sometimes|nullable|string',
            'tersedia' => 'sometimes|boolean',
        ]);

        $produk = Produk::create($validated);

        return response()->json([
            'message' => 'Produk berhasil ditambahkan',
            'data' => $produk->fresh(),
        ], 201);
    }

    // Melihat detail produk.
    public function show(Produk $produk)
    {
        return response()->json($produk);
    }

    // Memperbarui produk.
    public function update(Request $request, Produk $produk)
    {
        $validated = $request->validate([
            'nama_produk' => 'required|string|max:255',
            'harga' => 'required|numeric|min:0',
            'kategori' => 'sometimes|string|max:100',
            'deskripsi' => 'sometimes|nullable|string',
            'tersedia' => 'sometimes|boolean',
        ]);

        $produk->update($validated);

        return response()->json([
            'message' => 'Produk berhasil diperbarui',
            'data' => $produk->fresh(),
        ]);
    }

    // Mengubah status produk tersedia atau habis.
    public function ubahTersedia(Request $request, Produk $produk)
    {
        $validated = $request->validate([
            'tersedia' => 'required|boolean',
        ]);

        $produk->update($validated);

        return response()->json([
            'message' => $produk->tersedia
                ? 'Produk tersedia'
                : 'Produk ditandai habis',
            'data' => $produk->fresh(),
        ]);
    }

    // Menghapus produk.
    public function destroy(Produk $produk)
    {
        $produk->delete();

        return response()->json([
            'message' => 'Produk berhasil dihapus',
        ]);
    }
}
