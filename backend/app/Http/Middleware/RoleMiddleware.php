<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RoleMiddleware
{
    public function handle(Request $request, Closure $next, string ...$roles): Response
    {
        $user = auth()->user();

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Autentifikatsiyadan o\'tilmagan',
            ], 401);
        }

        if (!in_array($user->role->value, $roles)) {
            return response()->json([
                'success' => false,
                'message' => 'Sizda bu amalni bajarish uchun ruxsat yo\'q',
            ], 403);
        }

        return $next($request);
    }
}
