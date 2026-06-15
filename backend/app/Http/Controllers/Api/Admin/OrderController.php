<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\OrderResource;
use App\Models\Order;
use App\Enums\OrderStatus;
use App\Events\OrderStatusChanged;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class OrderController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;

        $orders = Order::where('restaurant_id', $restaurantId)
            ->with(['customer', 'waiter', 'courier', 'table', 'items.product', 'items.modifiers'])
            ->when($request->status, fn($q) => $q->where('status', $request->status))
            ->when($request->type, fn($q) => $q->where('type', $request->type))
            ->when($request->date, fn($q) => $q->whereDate('created_at', $request->date))
            ->when($request->search, fn($q) => $q->where('order_number', 'like', "%{$request->search}%"))
            ->orderByDesc('created_at')
            ->paginate($request->per_page ?? 20);

        return response()->json([
            'success' => true,
            'data'    => OrderResource::collection($orders),
            'meta'    => [
                'total'        => $orders->total(),
                'current_page' => $orders->currentPage(),
                'last_page'    => $orders->lastPage(),
            ],
        ]);
    }

    public function show(Order $order): JsonResponse
    {
        $order->load([
            'customer', 'waiter', 'courier', 'table',
            'items.product', 'items.modifiers',
            'payment', 'statusLogs.changedBy', 'review',
        ]);

        return response()->json([
            'success' => true,
            'data'    => new OrderResource($order),
        ]);
    }

    public function updateStatus(Request $request, Order $order): JsonResponse
    {
        $request->validate([
            'status' => 'required|in:' . implode(',', array_column(OrderStatus::cases(), 'value')),
            'notes'  => 'nullable|string',
        ]);

        $oldStatus = $order->status;
        $newStatus = OrderStatus::from($request->status);

        $order->update(['status' => $newStatus]);

        // Log yozish
        $order->statusLogs()->create([
            'from_status' => $oldStatus,
            'to_status'   => $newStatus,
            'changed_by'  => auth()->id(),
            'notes'       => $request->notes,
        ]);

        // Real-time event
        event(new OrderStatusChanged($order));

        return response()->json([
            'success' => true,
            'message' => 'Zakaz holati yangilandi',
            'data'    => new OrderResource($order),
        ]);
    }

    public function assignWaiter(Request $request, Order $order): JsonResponse
    {
        $request->validate([
            'waiter_id' => 'required|exists:users,id',
        ]);

        $order->update(['waiter_id' => $request->waiter_id]);

        return response()->json([
            'success' => true,
            'message' => 'Ofitsiant tayinlandi',
        ]);
    }

    public function assignCourier(Request $request, Order $order): JsonResponse
    {
        $request->validate([
            'courier_id' => 'required|exists:users,id',
        ]);

        $order->update(['courier_id' => $request->courier_id]);

        event(new OrderStatusChanged($order));

        return response()->json([
            'success' => true,
            'message' => 'Kuryer tayinlandi',
        ]);
    }

    public function cancel(Request $request, Order $order): JsonResponse
    {
        if (!$order->canBeCancelled()) {
            return response()->json([
                'success' => false,
                'message' => 'Bu zakazni bekor qilib bo\'lmaydi',
            ], 422);
        }

        $order->update([
            'status'              => OrderStatus::CANCELLED,
            'cancelled_at'        => now(),
            'cancellation_reason' => $request->reason,
        ]);

        $order->statusLogs()->create([
            'from_status' => $order->getOriginal('status'),
            'to_status'   => OrderStatus::CANCELLED,
            'changed_by'  => auth()->id(),
            'notes'       => $request->reason,
        ]);

        event(new OrderStatusChanged($order));

        return response()->json([
            'success' => true,
            'message' => 'Zakaz bekor qilindi',
        ]);
    }

    public function liveOrders(): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;

        $orders = Order::where('restaurant_id', $restaurantId)
            ->whereNotIn('status', ['completed', 'cancelled'])
            ->with(['customer', 'table', 'items.product', 'waiter', 'courier'])
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'success' => true,
            'data'    => OrderResource::collection($orders),
        ]);
    }
}
