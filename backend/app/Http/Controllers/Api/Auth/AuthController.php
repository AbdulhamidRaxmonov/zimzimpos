<?php

namespace App\Http\Controllers\Api\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\LoginRequest;
use App\Http\Requests\Auth\RegisterRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Enums\UserRole;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;
use Tymon\JWTAuth\Facades\JWTAuth;
use Tymon\JWTAuth\Exceptions\JWTException;

class AuthController extends Controller
{
    /**
     * Mijoz ro'yxatdan o'tish
     */
    public function register(RegisterRequest $request): JsonResponse
    {
        $user = User::create([
            'name'     => $request->name,
            'phone'    => $request->phone,
            'password' => Hash::make($request->password),
            'role'     => UserRole::CUSTOMER,
        ]);

        $token = JWTAuth::fromUser($user);

        return response()->json([
            'success' => true,
            'message' => 'Muvaffaqiyatli ro\'yxatdan o\'tdingiz',
            'data'    => [
                'user'  => new UserResource($user),
                'token' => $token,
                'token_type' => 'bearer',
                'expires_in' => config('jwt.ttl') * 60,
            ],
        ], 201);
    }

    /**
     * Login
     */
    public function login(LoginRequest $request): JsonResponse
    {
        $credentials = [
            'phone'    => $request->phone,
            'password' => $request->password,
        ];

        try {
            if (!$token = JWTAuth::attempt($credentials)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Telefon raqam yoki parol noto\'g\'ri',
                ], 401);
            }
        } catch (JWTException $e) {
            return response()->json([
                'success' => false,
                'message' => 'Token yaratishda xatolik',
            ], 500);
        }

        $user = JWTAuth::user();

        if (!$user->is_active) {
            return response()->json([
                'success' => false,
                'message' => 'Hisobingiz bloklangan. Admin bilan bog\'laning.',
            ], 403);
        }

        return response()->json([
            'success' => true,
            'message' => 'Muvaffaqiyatli kirdingiz',
            'data'    => [
                'user'       => new UserResource($user),
                'token'      => $token,
                'token_type' => 'bearer',
                'expires_in' => config('jwt.ttl') * 60,
            ],
        ]);
    }

    /**
     * Token yangilash
     */
    public function refresh(): JsonResponse
    {
        try {
            $token = JWTAuth::refresh(JWTAuth::getToken());
            return response()->json([
                'success' => true,
                'data'    => [
                    'token'      => $token,
                    'token_type' => 'bearer',
                    'expires_in' => config('jwt.ttl') * 60,
                ],
            ]);
        } catch (JWTException $e) {
            return response()->json([
                'success' => false,
                'message' => 'Token yangilab bo\'lmadi',
            ], 401);
        }
    }

    /**
     * Chiqish
     */
    public function logout(): JsonResponse
    {
        try {
            JWTAuth::invalidate(JWTAuth::getToken());
        } catch (JWTException $e) {
            // Token allaqachon eskirgan
        }

        return response()->json([
            'success' => true,
            'message' => 'Muvaffaqiyatli chiqdingiz',
        ]);
    }

    /**
     * Joriy foydalanuvchi
     */
    public function me(): JsonResponse
    {
        $user = auth()->user()->load('restaurant');
        return response()->json([
            'success' => true,
            'data'    => new UserResource($user),
        ]);
    }

    /**
     * Profil yangilash
     */
    public function updateProfile(Request $request): JsonResponse
    {
        $request->validate([
            'name'   => 'sometimes|string|max:100',
            'email'  => 'sometimes|email|unique:users,email,' . auth()->id(),
            'avatar' => 'sometimes|string',
        ]);

        $user = auth()->user();
        $user->update($request->only(['name', 'email', 'avatar', 'fcm_token']));

        return response()->json([
            'success' => true,
            'message' => 'Profil yangilandi',
            'data'    => new UserResource($user),
        ]);
    }

    /**
     * Parol o'zgartirish
     */
    public function changePassword(Request $request): JsonResponse
    {
        $request->validate([
            'old_password' => 'required|string',
            'new_password' => 'required|string|min:6|confirmed',
        ]);

        $user = auth()->user();

        if (!Hash::check($request->old_password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Eski parol noto\'g\'ri',
            ], 422);
        }

        $user->update(['password' => Hash::make($request->new_password)]);

        return response()->json([
            'success' => true,
            'message' => 'Parol muvaffaqiyatli o\'zgartirildi',
        ]);
    }
}
