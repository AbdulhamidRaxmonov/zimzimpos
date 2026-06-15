<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Enums\UserRole;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class StaffController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;

        $staff = User::where('restaurant_id', $restaurantId)
            ->whereIn('role', UserRole::staffRoles())
            ->when($request->role, fn($q) => $q->where('role', $request->role))
            ->when($request->search, fn($q) => $q->where(function ($q) use ($request) {
                $q->where('name', 'like', "%{$request->search}%")
                  ->orWhere('phone', 'like', "%{$request->search}%");
            }))
            ->orderBy('name')
            ->paginate(15);

        return response()->json([
            'success' => true,
            'data'    => UserResource::collection($staff),
            'meta'    => [
                'total'        => $staff->total(),
                'current_page' => $staff->currentPage(),
                'last_page'    => $staff->lastPage(),
            ],
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $request->validate([
            'name'     => 'required|string|max:100',
            'phone'    => 'required|string|unique:users,phone',
            'password' => 'required|string|min:6',
            'role'     => 'required|in:waiter,chef,courier,cashier',
        ]);

        $restaurantId = auth()->user()->restaurant_id;

        $staff = User::create([
            'name'          => $request->name,
            'phone'         => $request->phone,
            'password'      => Hash::make($request->password),
            'role'          => $request->role,
            'restaurant_id' => $restaurantId,
            'avatar'        => $request->avatar,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Xodim qo\'shildi',
            'data'    => new UserResource($staff),
        ], 201);
    }

    public function update(Request $request, User $user): JsonResponse
    {
        $request->validate([
            'name'  => 'sometimes|string|max:100',
            'phone' => 'sometimes|string|unique:users,phone,' . $user->id,
            'role'  => 'sometimes|in:waiter,chef,courier,cashier',
        ]);

        $user->update($request->only(['name', 'phone', 'role', 'is_active', 'avatar']));

        if ($request->password) {
            $request->validate(['password' => 'string|min:6']);
            $user->update(['password' => Hash::make($request->password)]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Xodim ma\'lumotlari yangilandi',
            'data'    => new UserResource($user),
        ]);
    }

    public function destroy(User $user): JsonResponse
    {
        $user->delete();

        return response()->json([
            'success' => true,
            'message' => 'Xodim o\'chirildi',
        ]);
    }

    public function toggleActive(User $user): JsonResponse
    {
        $user->update(['is_active' => !$user->is_active]);

        return response()->json([
            'success' => true,
            'message' => $user->is_active ? 'Xodim faollashtirildi' : 'Xodim bloklandi',
            'data'    => ['is_active' => $user->is_active],
        ]);
    }

    public function shiftHistory(User $user): JsonResponse
    {
        $shifts = $user->shifts()
            ->orderByDesc('started_at')
            ->paginate(15);

        return response()->json([
            'success' => true,
            'data'    => $shifts,
        ]);
    }
}
