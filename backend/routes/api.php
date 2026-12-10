
<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\ProdukController;
use App\Http\Controllers\Api\PenjualanController;
use App\Http\Controllers\Api\DetailPenjualanController;
use App\Http\Controllers\Api\PengeluaranController;
use App\Http\Controllers\Api\AdminController;
use App\Http\Controllers\Api\PelangganController;
use App\Http\Controllers\Api\PesananController;
use App\Http\Controllers\Api\AdminPesananController;

// PUBLIK: katalog produk dan autentikasi
Route::get('/produk', [ProdukController::class, 'index']);
Route::get('/produk/{produk}', [ProdukController::class, 'show']);

Route::post('/login', [AdminController::class, 'login']);
Route::post('/pelanggan/register', [PelangganController::class, 'register']);
Route::post('/pelanggan/login', [PelangganController::class, 'login']);

// ROLE PELANGGAN
Route::middleware(['auth:sanctum', 'role:pelanggan'])->group(function () {
    Route::get('/pelanggan/me', [PelangganController::class, 'me']);
    Route::post('/pelanggan/logout', [PelangganController::class, 'logout']);

    Route::get('/pesanan', [PesananController::class, 'index']);
    Route::post('/pesanan', [PesananController::class, 'store']);
    Route::get('/pesanan/{pesanan}', [PesananController::class, 'show']);
});

// ROLE ADMIN
Route::middleware(['auth:sanctum', 'role:admin'])->group(function () {
    Route::post('/logout', [AdminController::class, 'logout']);

    // Produk
    Route::apiResource('produk', ProdukController::class)
        ->only(['store', 'update', 'destroy']);

    Route::patch('/produk/{produk}/tersedia', [ProdukController::class, 'ubahTersedia']);

    // Penjualan dan pengeluaran lama
    Route::apiResource('penjualan', PenjualanController::class);
    Route::apiResource('detail-penjualan', DetailPenjualanController::class);
    Route::apiResource('pengeluaran', PengeluaranController::class);

    // Pesanan admin
    Route::get('/admin/pesanan', [AdminPesananController::class, 'index']);
    Route::get('/admin/pesanan/{pesanan}', [AdminPesananController::class, 'show']);
    Route::patch('/admin/pesanan/{pesanan}/status', [AdminPesananController::class, 'ubahStatus']);
    Route::patch('/admin/pesanan/{pesanan}/ongkir', [AdminPesananController::class, 'ubahOngkir']);
    Route::patch('/admin/pesanan/{pesanan}/bayar', [AdminPesananController::class, 'ubahBayar']);
});
