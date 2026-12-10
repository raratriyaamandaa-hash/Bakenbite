<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Penjualan;
use Illuminate\Http\Request;

class PenjualanController extends Controller
{
    public function index()
    {
        return response()->json(
            Penjualan::with([
                'detailPenjualan.produk',
                'pesanan',
            ])->get()
        );
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'tanggal_penjualan' => 'required|date',
            'nama_pelanggan' => 'required|string|max:255',
            'total_harga' => 'required|numeric|min:0',
        ]);

        $penjualan = Penjualan::create($validated);

        return response()->json([
            'message' => 'Penjualan berhasil ditambahkan',
            'data' => $penjualan,
        ], 201);
    }

    public function show(Penjualan $penjualan)
    {
        $penjualan->load([
            'detailPenjualan.produk',
            'pesanan',
        ]);

        return response()->json($penjualan);
    }

    public function update(Request $request, Penjualan $penjualan)
    {
        $validated = $request->validate([
            'tanggal_penjualan' => 'required|date',
            'nama_pelanggan' => 'required|string|max:255',
            'total_harga' => 'required|numeric|min:0',
        ]);

        $penjualan->update($validated);

        return response()->json([
            'message' => 'Penjualan berhasil diperbarui',
            'data' => $penjualan->fresh()->load('pesanan'),
        ]);
    }

    public function destroy(Penjualan $penjualan)
    {
        $penjualan->delete();

        return response()->json([
            'message' => 'Penjualan berhasil dihapus',
        ]);
    }
}
