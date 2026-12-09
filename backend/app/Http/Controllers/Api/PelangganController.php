<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
class PelangganController extends Controller
{
    // Registrasi pelanggan
    public function register(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'password' => 'required|string|min:8',
        ]);

        $pelanggan = User::create([
            'name' => $validated['name'],
            'email' => $validated['email'],
            'password' => Hash::make($validated['password']),
        ]);

        $token = $pelanggan->createToken('bakenbite-pelanggan')->plainTextToken;

        return response()->json([
            'message' => 'Registrasi berhasil',
            'token' => $token,
            'pelanggan' => [
                'id' => $pelanggan->id,
                'name' => $pelanggan->name,
                'email' => $pelanggan->email,
            ],
        ], 201);
    }

    // Login pelanggan
    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
        ]);

        $pelanggan = User::where('email', $request->email)->first();

        if (
            !$pelanggan ||
            !Hash::check($request->password, $pelanggan->password)
        ) {
            return response()->json([
                'message' => 'Email atau password salah',
            ], 401);
        }

        $token = $pelanggan->createToken('bakenbite-pelanggan')->plainTextToken;

        return response()->json([
            'message' => 'Login berhasil',
            'token' => $token,
            'pelanggan' => [
                'id' => $pelanggan->id,
                'name' => $pelanggan->name,
                'email' => $pelanggan->email,
            ],
        ]);
    }

    // Logout pelanggan
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logout berhasil',
        ]);
    }
}
