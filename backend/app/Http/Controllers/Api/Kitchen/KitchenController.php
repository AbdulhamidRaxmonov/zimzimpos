<?php

namespace App\Http\Controllers\Api\Kitchen;

use App\Http\Controllers\Controller;
use App\Http\Resources\OrderResource;
use App\Models\Order;
use App\Models\OrderItem;
use App\Enums\OrderStatus;
use App\Events\OrderStatusChanged;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class KitchenController extends Controller
{
    /**
     * Oshpaz uchun - tayyorlanishi kerak bo'lgan zakazlar
     */
    public function queue(): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;

        $orders = Order::where('restaurant_id', $restaurantId)
            ->whereIn('status', ['confirmed', 'cooking'])
            ->with(['items.product', 'table', 'waiter'])
            ->orderBy('created_at')
            ->get();

        return response()->json([
            'success' => true,
            'data'    => OrderResource::collection($orders),
        ]);
    }

    /**
     * Zakazni qabul qilish (tayyorlashni boshlash)
     */
    public function startCooking(Order $order): JsonResponse
    {
        if ($order->status !== OrderStatus::CONFIRMED) {
            return response()->json([
                'success' => false,
                'message' => 'Zakaz holati noto\'g\'ri',
            ], 422);
        }

        $order->update(['status' => OrderStatus::COOKING]);

        $order->statusLogs()->create([
            'from_status' => OrderStatus::CONFIRMED,
            'to_status'   => OrderStatus::COOKING,
            'changed_by'  => auth()->id(),
        ]);

        event(new OrderStatusChanged($order));

        return response()->json([
            'success' => true,
            'message' => 'Zakaz qabul qilindi, tayyorlash boshlandi',
            'data'    => new OrderResource($order),
        ]);
    }

    /**
     * Zakaz tayyor
     */
    public function markReady(Order $order): JsonResponse
    {
        if (!in_array($order->status, [OrderStatus::CONFIRMED, OrderStatus::COOKING])) {
            return response()->json([
                'success' => false,
                'message' => 'Zakaz holati noto\'g\'ri',
            ], 422);
        }

        $order->update(['status' => OrderStatus::READY]);

        $order->statusLogs()->create([
            'from_status' => $order->getOriginal('status'),
            'to_status'   => OrderStatus::READY,
            'changed_by'  => auth()->id(),
        ]);

        event(new OrderStatusChanged($order));

        return response()->json([
            'success' => true,
            'message' => 'Zakaz tayyor! Ofitsiant/kuryer chaqirildi',
            'data'    => new OrderResource($order),
        ]);
    }

    /**
     * Alohida mahsulot tayyorlandi
     */
    public function markItemReady(OrderItem $orderItem): JsonResponse
    {
        $orderItem->update(['is_ready' => true]);

        // Barcha mahsulotlar tayyor bo'lsa, zakazni tayyor deb belgilash
        $order = $orderItem->order;
        $allReady = $order->items()->where('is_ready', false)->doesntExist();

        if ($allReady) {
            $order->update(['status' => OrderStatus::READY]);
            event(new OrderStatusChanged($order));
        }

        return response()->json([
            'success' => true,
            'message' => 'Mahsulot tayyor',
            'data'    => ['all_ready' => $allReady],
        ]);
    }

    /**
     * Bugungi statistika (oshpaz uchun)
     */
    public function statistics(): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;

        $stats = [
            'pending_count'   => Order::where('restaurant_id', $restaurantId)
                ->whereIn('status', ['confirmed', 'cooking'])->count(),
            'ready_count'     => Order::where('restaurant_id', $restaurantId)
                ->where('status', 'ready')->count(),
            'completed_today' => Order::where('restaurant_id', $restaurantId)
                ->whereDate('created_at', today())
                ->where('status', 'completed')->count(),
            'avg_cook_time'   => 15, // daqiqa - haqiqiy hisobga olish mumkin
        ];

        return response()->json([
            'success' => true,
            'data'    => $stats,
        ]);
    }
}
