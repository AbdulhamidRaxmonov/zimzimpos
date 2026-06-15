<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\TableResource;
use App\Models\Table;
use App\Enums\TableStatus;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class TableController extends Controller
{
    public function index(): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;

        $tables = Table::where('restaurant_id', $restaurantId)
            ->with(['activeOrder.items', 'activeOrder.waiter'])
            ->orderBy('floor')
            ->orderBy('number')
            ->get();

        return response()->json([
            'success' => true,
            'data'    => TableResource::collection($tables),
        ]);
    }

    public function show(Table $table): JsonResponse
    {
        $table->load(['activeOrder.items.product', 'activeOrder.customer', 'reservations']);

        return response()->json([
            'success' => true,
            'data'    => new TableResource($table),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $request->validate([
            'number'   => 'required|integer',
            'capacity' => 'required|integer|min:1',
        ]);

        $restaurantId = auth()->user()->restaurant_id;

        $table = Table::create([
            ...$request->only(['number', 'name', 'capacity', 'floor', 'section', 'x_position', 'y_position', 'shape']),
            'restaurant_id' => $restaurantId,
            'qr_code'       => Str::uuid(),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Stol qo\'shildi',
            'data'    => new TableResource($table),
        ], 201);
    }

    public function update(Request $request, Table $table): JsonResponse
    {
        $table->update($request->only([
            'number', 'name', 'capacity', 'floor', 'section',
            'x_position', 'y_position', 'shape', 'is_active',
        ]));

        return response()->json([
            'success' => true,
            'message' => 'Stol yangilandi',
            'data'    => new TableResource($table),
        ]);
    }

    public function destroy(Table $table): JsonResponse
    {
        if ($table->status === TableStatus::OCCUPIED) {
            return response()->json([
                'success' => false,
                'message' => 'Band stolni o\'chirib bo\'lmaydi',
            ], 422);
        }

        $table->delete();

        return response()->json([
            'success' => true,
            'message' => 'Stol o\'chirildi',
        ]);
    }

    public function updateStatus(Request $request, Table $table): JsonResponse
    {
        $request->validate([
            'status' => 'required|in:available,occupied,reserved,cleaning',
        ]);

        $table->update(['status' => $request->status]);

        return response()->json([
            'success' => true,
            'message' => 'Stol holati yangilandi',
            'data'    => new TableResource($table),
        ]);
    }

    public function floorPlan(): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;

        $tables = Table::where('restaurant_id', $restaurantId)
            ->where('is_active', true)
            ->with(['activeOrder'])
            ->get()
            ->groupBy('floor');

        return response()->json([
            'success' => true,
            'data'    => $tables,
        ]);
    }

    public function generateQr(Table $table): JsonResponse
    {
        $table->update(['qr_code' => Str::uuid()]);

        return response()->json([
            'success' => true,
            'message' => 'QR kod yangilandi',
            'data'    => [
                'qr_code' => $table->qr_code,
                'qr_url'  => url("/api/tables/{$table->qr_code}/menu"),
            ],
        ]);
    }
}
