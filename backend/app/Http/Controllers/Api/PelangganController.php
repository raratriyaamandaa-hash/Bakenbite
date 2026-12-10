<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Pelanggan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class PelangganController extends Controller
{
    private function normalisasiWa(Request $request): void
    {
        // Simpan hanya angka, supaya "0812-3456 789" dan "08123456789" dianggap sama.
        $request->merge([
            'no_wa' => preg_replace('/\D+/', '', (string) $request->input('no_wa')),
        ]);
    }

    private function balasan(Pelanggan $pelanggan, string $pesan, int $status = 200)
    {
        $token = $pelanggan->createToken('bakenbite-pelanggan')->plainTextToken;

        return response()->json([
            'message' => $pesan,
            'token' => $token,
            'role' => 'pelanggan',
            'pelanggan' => $this->data($pelanggan),
        ], $status);
    }

    private function data(Pelanggan $p): array
    {
        return [
            'id_pelanggan' => $p->id_pelanggan,
            'nama' => $p->nama,
            'no_wa' => $p->no_wa,
        ];
    }

    public function register(Request $request)
    {
        $this->normalisasiWa($request);

        $validated = $request->validate([
            'nama' => 'required|string|max:100',
            'no_wa' => 'required|string|min:9|max:16|unique:pelanggan,no_wa',
            'password' => 'required|string|min:6',
        ], [
            'no_wa.unique' => 'Nomor WhatsApp ini sudah terdaftar. Silakan masuk.',
            'no_wa.min' => 'Nomor WhatsApp tidak valid.',
            'password.min' => 'Password minimal 6 karakter.',
        ]);

        $pelanggan = Pelanggan::create([
            'nama' => $validated['nama'],
            'no_wa' => $validated['no_wa'],
            'password' => Hash::make($validated['password']),
        ]);

        return $this->balasan($pelanggan, 'Pendaftaran berhasil', 201);
    }

    public function login(Request $request)
    {
        $this->normalisasiWa($request);

        $request->validate([
            'no_wa' => 'required|string',
            'password' => 'required|string',
        ]);

        $pelanggan = Pelanggan::where('no_wa', $request->no_wa)->first();

        if (!$pelanggan || !Hash::check($request->password, $pelanggan->password)) {
            return response()->json([
                'message' => 'Nomor WhatsApp atau password salah',
            ], 401);
        }

        return $this->balasan($pelanggan, 'Login berhasil');
    }

    public function me(Request $request)
    {
        return response()->json($this->data($request->user()));
    }

        public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logout berhasil',
        ]);
    }
}
