<?php

namespace App\Http\Middleware;

use App\Models\Admin;
use App\Models\Pelanggan;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Membatasi endpoint berdasarkan role akun yang memegang token.
 * Pemakaian di route: ->middleware('role:admin') atau 'role:pelanggan'
 */
class EnsureRole
{
    public function handle(Request $request, Closure $next, string $role): Response
    {
        $user = $request->user();

        $ok = match ($role) {
            'admin' => $user instanceof Admin,
            'pelanggan' => $user instanceof Pelanggan,
            default => false,
        };

        if (! $ok) {
            return response()->json([
                'message' => 'Akses ditolak untuk role akun ini.',
            ], 403);
        }

        return $next($request);
    }
}
