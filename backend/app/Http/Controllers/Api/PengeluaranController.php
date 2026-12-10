<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Pengeluaran;
use Illuminate\Http\Request;

class PengeluaranController extends Controller
{
    public function index()
    {
        return response()->json(
            Pengeluaran::with('penjualan')
                ->orderByDesc('tanggal_pengeluaran')
                ->orderByDesc('id_pengeluaran')
                ->get()
        );
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'id_penjualan' => 'nullable|exists:penjualan,id_penjualan',
            'nama_pengeluaran' => 'required|string|max:255',
            'kategori' => 'required|string|max:100',
            'tanggal_pengeluaran' => 'required|date',
            'total_jumlah' => 'required|numeric|min:0.01',
        ]);

        $pengeluaran = Pengeluaran::create($validated);

        return response()->json([
            'message' => 'Pengeluaran berhasil ditambahkan.',
            'data' => $pengeluaran->load('penjualan'),
        ], 201);
    }

    public function show(Pengeluaran $pengeluaran)
    {
        return response()->json($pengeluaran->load('penjualan'));
    }

    public function update(Request $request, Pengeluaran $pengeluaran)
    {
        $validated = $request->validate([
            'id_penjualan' => 'nullable|exists:penjualan,id_penjualan',
            'nama_pengeluaran' => 'required|string|max:255',
            'kategori' => 'required|string|max:100',
            'tanggal_pengeluaran' => 'required|date',
            'total_jumlah' => 'required|numeric|min:0.01',
        ]);

        $pengeluaran->update($validated);

        return response()->json([
            'message' => 'Pengeluaran berhasil diperbarui.',
            'data' => $pengeluaran->fresh()->load('penjualan'),
        ]);
    }

    public function destroy(Pengeluaran $pengeluaran)
    {
        $pengeluaran->delete();

        return response()->json([
            'message' => 'Pengeluaran berhasil dihapus.',
        ]);
    }
}
