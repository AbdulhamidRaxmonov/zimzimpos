<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\RestaurantResource;
use App\Models\Restaurant;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class RestaurantController extends Controller
{
    public function index(): JsonResponse
    {
        $restaurants = Restaurant::with(['users' => fn($q) => $q->where('role', 'admin')])
            ->withCount(['orders', 'products', 'tables'])
            ->paginate(15);

        return response()->json([
            'success' => true,
            'data'    => RestaurantResource::collection($restaurants),
            'meta'    => [
                'total'        => $restaurants->total(),
                'current_page' => $restaurants->currentPage(),
                'last_page'    => $restaurants->lastPage(),
            ],
        ]);
    }

    public function show(Restaurant $restaurant): JsonResponse
    {
        $restaurant->load([
            'categories.products',
            'tables',
            'users' => fn($q) => $q->whereIn('role', ['admin', 'waiter', 'chef', 'courier']),
        ]);

        return response()->json([
            'success' => true,
            'data'    => new RestaurantResource($restaurant),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $request->validate([
            'name'    => 'required|string|max:200',
            'phone'   => 'required|string',
            'address' => 'required|string',
        ]);

        $restaurant = Restaurant::create([
            ...$request->only([
                'name', 'description', 'logo', 'banner', 'phone', 'address',
                'latitude', 'longitude', 'city', 'working_hours',
                'is_delivery_available', 'delivery_fee', 'min_order_amount',
                'delivery_radius_km', 'tax_percent', 'service_charge_percent',
                'telegram_bot_token', 'telegram_chat_id',
            ]),
            'slug' => Str::slug($request->name) . '-' . Str::random(4),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Restoran yaratildi',
            'data'    => new RestaurantResource($restaurant),
        ], 201);
    }

    public function update(Request $request, Restaurant $restaurant): JsonResponse
    {
        $restaurant->update($request->only([
            'name', 'description', 'logo', 'banner', 'phone', 'address',
            'latitude', 'longitude', 'city', 'working_hours', 'is_active',
            'is_delivery_available', 'delivery_fee', 'min_order_amount',
            'delivery_radius_km', 'tax_percent', 'service_charge_percent',
            'telegram_bot_token', 'telegram_chat_id',
            'payme_merchant_id', 'click_merchant_id',
        ]));

        return response()->json([
            'success' => true,
            'message' => 'Restoran ma\'lumotlari yangilandi',
            'data'    => new RestaurantResource($restaurant),
        ]);
    }

    public function statistics(Restaurant $restaurant): JsonResponse
    {
        $today = now()->toDateString();

        $stats = [
            'today_orders'   => $restaurant->orders()->whereDate('created_at', $today)->count(),
            'today_revenue'  => $restaurant->orders()->whereDate('created_at', $today)
                ->where('status', 'completed')->sum('total'),
            'active_orders'  => $restaurant->orders()->active()->count(),
            'total_products' => $restaurant->products()->active()->count(),
            'total_tables'   => $restaurant->tables()->where('is_active', true)->count(),
            'occupied_tables'=> $restaurant->tables()->where('status', 'occupied')->count(),
            'total_staff'    => $restaurant->users()
                ->whereIn('role', ['waiter', 'chef', 'courier', 'cashier'])->count(),
            'avg_rating'     => $restaurant->reviews()->avg('rating') ?? 0,
            'total_reviews'  => $restaurant->reviews()->count(),
            'monthly_revenue'=> $restaurant->orders()
                ->whereMonth('created_at', now()->month)
                ->where('status', 'completed')->sum('total'),
        ];

        // Haftalik statistika
        $weeklyRevenue = [];
        for ($i = 6; $i >= 0; $i--) {
            $date = now()->subDays($i);
            $weeklyRevenue[] = [
                'date'    => $date->toDateString(),
                'day'     => $date->format('D'),
                'revenue' => $restaurant->orders()
                    ->whereDate('created_at', $date)
                    ->where('status', 'completed')
                    ->sum('total'),
                'orders'  => $restaurant->orders()
                    ->whereDate('created_at', $date)->count(),
            ];
        }

        $stats['weekly_revenue'] = $weeklyRevenue;

        // Top mahsulotlar
        $stats['top_products'] = \DB::table('order_items')
            ->join('orders', 'orders.id', '=', 'order_items.order_id')
            ->join('products', 'products.id', '=', 'order_items.product_id')
            ->where('orders.restaurant_id', $restaurant->id)
            ->whereMonth('orders.created_at', now()->month)
            ->groupBy('order_items.product_id', 'order_items.product_name')
            ->selectRaw('order_items.product_id, order_items.product_name, SUM(order_items.quantity) as total_qty, SUM(order_items.total_price) as total_revenue')
            ->orderByDesc('total_qty')
            ->limit(5)
            ->get();

        return response()->json([
            'success' => true,
            'data'    => $stats,
        ]);
    }
}
