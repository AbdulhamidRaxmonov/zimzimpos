<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\Payment;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ReportController extends Controller
{
    public function daily(Request $request): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;
        $date = $request->date ?? today()->toDateString();

        $orders = Order::where('restaurant_id', $restaurantId)
            ->whereDate('created_at', $date)
            ->get();

        $completedOrders = $orders->where('status', 'completed');

        $report = [
            'date'             => $date,
            'total_orders'     => $orders->count(),
            'completed_orders' => $completedOrders->count(),
            'cancelled_orders' => $orders->where('status', 'cancelled')->count(),
            'total_revenue'    => $completedOrders->sum('total'),
            'average_check'    => $completedOrders->avg('total') ?? 0,
            'by_type'          => [
                'dine_in'  => $orders->where('type', 'dine_in')->count(),
                'takeaway' => $orders->where('type', 'takeaway')->count(),
                'delivery' => $orders->where('type', 'delivery')->count(),
            ],
            'by_payment'       => [
                'cash'  => $completedOrders->where('payment_method', 'cash')->sum('total'),
                'payme' => $completedOrders->where('payment_method', 'payme')->sum('total'),
                'click' => $completedOrders->where('payment_method', 'click')->sum('total'),
                'card'  => $completedOrders->where('payment_method', 'card')->sum('total'),
            ],
        ];

        // Soatlik taqsimot
        $hourly = [];
        for ($h = 0; $h < 24; $h++) {
            $count = $orders->filter(fn($o) => $o->created_at->hour === $h)->count();
            $hourly[] = ['hour' => sprintf('%02d:00', $h), 'count' => $count];
        }
        $report['hourly_orders'] = $hourly;

        // Eng ko'p sotilgan mahsulotlar
        $report['top_items'] = DB::table('order_items')
            ->join('orders', 'orders.id', '=', 'order_items.order_id')
            ->whereDate('orders.created_at', $date)
            ->where('orders.restaurant_id', $restaurantId)
            ->groupBy('order_items.product_id', 'order_items.product_name')
            ->selectRaw('order_items.product_name, SUM(order_items.quantity) as qty, SUM(order_items.total_price) as revenue')
            ->orderByDesc('qty')
            ->limit(10)
            ->get();

        return response()->json([
            'success' => true,
            'data'    => $report,
        ]);
    }

    public function monthly(Request $request): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;
        $month = $request->month ?? now()->month;
        $year  = $request->year ?? now()->year;

        $daily = DB::table('orders')
            ->where('restaurant_id', $restaurantId)
            ->whereYear('created_at', $year)
            ->whereMonth('created_at', $month)
            ->whereIn('status', ['completed'])
            ->selectRaw('DATE(created_at) as date, COUNT(*) as orders, SUM(total) as revenue')
            ->groupBy('date')
            ->orderBy('date')
            ->get();

        $summary = DB::table('orders')
            ->where('restaurant_id', $restaurantId)
            ->whereYear('created_at', $year)
            ->whereMonth('created_at', $month)
            ->selectRaw('
                COUNT(*) as total_orders,
                SUM(CASE WHEN status = "completed" THEN 1 ELSE 0 END) as completed,
                SUM(CASE WHEN status = "cancelled" THEN 1 ELSE 0 END) as cancelled,
                SUM(CASE WHEN status = "completed" THEN total ELSE 0 END) as revenue
            ')
            ->first();

        return response()->json([
            'success' => true,
            'data'    => [
                'summary' => $summary,
                'daily'   => $daily,
                'month'   => $month,
                'year'    => $year,
            ],
        ]);
    }

    public function shifts(Request $request): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;

        $shifts = \App\Models\Shift::where('restaurant_id', $restaurantId)
            ->with('user')
            ->when($request->date, fn($q) => $q->whereDate('started_at', $request->date))
            ->orderByDesc('started_at')
            ->paginate(20);

        return response()->json([
            'success' => true,
            'data'    => $shifts,
        ]);
    }

    public function startShift(Request $request): JsonResponse
    {
        $user = auth()->user();

        $activeShift = \App\Models\Shift::where('restaurant_id', $user->restaurant_id)
            ->where('user_id', $user->id)
            ->whereNull('ended_at')
            ->first();

        if ($activeShift) {
            return response()->json([
                'success' => false,
                'message' => 'Sizda allaqachon faol smena bor',
                'data'    => $activeShift,
            ], 422);
        }

        $shift = \App\Models\Shift::create([
            'restaurant_id' => $user->restaurant_id,
            'user_id'       => $user->id,
            'started_at'    => now(),
            'opening_cash'  => $request->opening_cash ?? 0,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Smena boshlandi',
            'data'    => $shift,
        ], 201);
    }

    public function endShift(Request $request): JsonResponse
    {
        $user = auth()->user();

        $shift = \App\Models\Shift::where('restaurant_id', $user->restaurant_id)
            ->where('user_id', $user->id)
            ->whereNull('ended_at')
            ->firstOrFail();

        $shiftOrders = Order::where('restaurant_id', $user->restaurant_id)
            ->where('status', 'completed')
            ->whereBetween('created_at', [$shift->started_at, now()])
            ->get();

        $shift->update([
            'ended_at'      => now(),
            'closing_cash'  => $request->closing_cash ?? 0,
            'total_orders'  => $shiftOrders->count(),
            'total_revenue' => $shiftOrders->sum('total'),
            'total_cash'    => $shiftOrders->where('payment_method', 'cash')->sum('total'),
            'total_card'    => $shiftOrders->whereIn('payment_method', ['card', 'payme', 'click'])->sum('total'),
            'notes'         => $request->notes,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Smena yakunlandi',
            'data'    => $shift,
        ]);
    }
}
