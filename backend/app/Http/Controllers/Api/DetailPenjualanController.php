<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DetailPenjualan;
use Illuminate\Http\Request;

class DetailPenjualanController extends Controller
{
    public function index()
    {
        return response()->json(
            DetailPenjualan::with(['penjualan', 'produk'])->get()
        );
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'id_penjualan' => 'required|exists:penjualan,id_penjualan',
            'id_produk' => 'required|exists:produk,id_produk',
            'jumlah' => 'required|integer|min:1',
            'harga_satuan' => 'required|numeric|min:0',
            'subtotal' => 'required|numeric|min:0',
        ]);

        $detail = DetailPenjualan::create($validated);

        return response()->json([
            'message' => 'Detail penjualan berhasil ditambahkan',
            'data' => $detail->load(['penjualan', 'produk']),
        ], 201);
    }

    public function show(DetailPenjualan $detailPenjualan)
    {
        return response()->json(
            $detailPenjualan->load(['penjualan', 'produk'])
        );
    }

    public function update(
        Request $request,
        DetailPenjualan $detailPenjualan
    ) {
        $validated = $request->validate([
            'id_penjualan' => 'required|exists:penjualan,id_penjualan',
            'id_produk' => 'required|exists:produk,id_produk',
            'jumlah' => 'required|integer|min:1',
            'harga_satuan' => 'required|numeric|min:0',
            'subtotal' => 'required|numeric|min:0',
        ]);

        $detailPenjualan->update($validated);

        return response()->json([
            'message' => 'Detail penjualan berhasil diperbarui',
            'data' => $detailPenjualan->load(['penjualan', 'produk']),
        ]);
    }

    public function destroy(DetailPenjualan $detailPenjualan)
    {
        $detailPenjualan->delete();

        return response()->json([
            'message' => 'Detail penjualan berhasil dihapus',
        ]);
    }
}
