<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DetailPenjualan;
use App\Models\Pesanan;
use App\Models\Penjualan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

/** Pesanan dari sisi ADMIN: melihat semua pesanan, terima/tolak, ubah status. */
class AdminPesananController extends Controller
{
    public function index(Request $request)
    {
        $query = Pesanan::with('items')->orderByDesc('id_pesanan');

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        return response()->json($query->get());
    }

    public function show(Pesanan $pesanan)
    {
        return response()->json($pesanan->load('items'));
    }

    public function ubahStatus(Request $request, Pesanan $pesanan)
    {
        $validated = $request->validate([
            'status' => ['required', Rule::in(Pesanan::STATUS)],
        ]);

        if (in_array($pesanan->status, ['selesai', 'ditolak'], true)) {
            return response()->json([
                'message' => 'Pesanan sudah ' . $pesanan->status . ' dan tidak bisa diubah lagi.',
            ], 422);
        }

        if (
    $validated['status'] === 'selesai' &&
    $pesanan->pengambilan === 'diantar' &&
    $pesanan->ongkir === null
) {
    return response()->json([
        'message' => 'Ongkir harus ditetapkan sebelum pesanan diselesaikan.',
    ], 422);
}

        DB::transaction(function () use ($pesanan, $validated) {
            $pesanan->update(['status' => $validated['status']]);

            // Pesanan selesai otomatis tercatat sebagai penjualan,
            // sehingga masuk ke Dashboard, Riwayat, dan Laporan.
            if ($validated['status'] === 'selesai' && ! $pesanan->id_penjualan) {
                $penjualan = Penjualan::create([
                    'tanggal_penjualan' => now()->toDateString(),
                    'nama_pelanggan' => $pesanan->nama_pemesan,
                    'total_harga' => $pesanan->subtotal, // penjualan produk, tanpa ongkir
                ]);

                foreach ($pesanan->items as $item) {
                    DetailPenjualan::create([
                        'id_penjualan' => $penjualan->id_penjualan,
                        'id_produk' => $item->id_produk,
                        'jumlah' => $item->jumlah,
                        'harga_satuan' => $item->harga_satuan,
                        'subtotal' => $item->subtotal,
                    ]);
                }

                $pesanan->update(['id_penjualan' => $penjualan->id_penjualan]);
            }
        });

        return response()->json([
            'message' => 'Status pesanan diperbarui',
            'data' => $pesanan->fresh()->load('items'),
        ]);
    }

        public function ubahOngkir(Request $request, Pesanan $pesanan)
    {
        $validated = $request->validate([
            'ongkir' => 'required|numeric|min:0',
        ]);

        if ($pesanan->pengambilan !== 'diantar') {
            return response()->json([
                'message' => 'Pesanan ambil sendiri tidak memiliki ongkir.',
            ], 422);
        }

        if (in_array($pesanan->status, ['selesai', 'ditolak'], true)) {
            return response()->json([
                'message' => 'Pesanan sudah tidak dapat diubah.',
            ], 422);
        }

        $ongkir = $validated['ongkir'];

        $pesanan->update([
            'ongkir' => $ongkir,
            'total' => $pesanan->subtotal + $ongkir,
        ]);

        return response()->json([
            'message' => 'Ongkir berhasil diperbarui.',
            'data' => $pesanan->fresh()->load('items'),
        ]);
    }


public function ubahBayar(Request $request, Pesanan $pesanan)
{
    $validated = $request->validate([
        'sudah_dibayar' => 'required|boolean',
    ]);

    if ($pesanan->status === 'ditolak') {
        return response()->json([
            'message' => 'Pesanan yang ditolak tidak dapat diperbarui status pembayarannya.',
        ], 422);
    }

    if ($pesanan->total === null) {
        return response()->json([
            'message' => 'Ongkir harus ditetapkan sebelum pembayaran diperbarui.',
        ], 422);
    }

    if ($pesanan->sudah_dibayar && ! $validated['sudah_dibayar']) {
        return response()->json([
            'message' => 'Pembayaran yang sudah dikonfirmasi tidak dapat dibatalkan.',
        ], 422);
    }

    $pesanan->update($validated);

    return response()->json([
        'message' => 'Status pembayaran diperbarui.',
        'data' => $pesanan->fresh()->load('items'),
    ]);
}

}
