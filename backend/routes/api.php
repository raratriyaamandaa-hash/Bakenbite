<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\ProdukController;
use App\Http\Controllers\Api\PenjualanController;
use App\Http\Controllers\Api\DetailPenjualanController;
use App\Http\Controllers\Api\PengeluaranController;
use App\Http\Controllers\Api\AdminController;
use App\Http\Controllers\Api\PelangganController;

Route::apiResource('produk', ProdukController::class);
Route::apiResource('penjualan', PenjualanController::class);
Route::apiResource('detail-penjualan', DetailPenjualanController::class);
Route::apiResource('pengeluaran', PengeluaranController::class);

Route::post('/login', [AdminController::class, 'login']);

// Autentikasi pelanggan
Route::post('/pelanggan/register', [PelangganController::class, 'register']);
Route::post('/pelanggan/login', [PelangganController::class, 'login']);

// Logout pelanggan
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AdminController::class, 'logout']);
    Route::post('/pelanggan/logout', [PelangganController::class, 'logout']);
});
