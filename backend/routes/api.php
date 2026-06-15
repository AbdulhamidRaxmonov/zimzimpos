<?php

use App\Http\Controllers\Api\Auth\AuthController;
use App\Http\Controllers\Api\Admin\RestaurantController;
use App\Http\Controllers\Api\Admin\ProductController;
use App\Http\Controllers\Api\Admin\OrderController as AdminOrderController;
use App\Http\Controllers\Api\Admin\TableController;
use App\Http\Controllers\Api\Admin\StaffController;
use App\Http\Controllers\Api\Admin\ReportController;
use App\Http\Controllers\Api\Customer\MenuController;
use App\Http\Controllers\Api\Customer\OrderController as CustomerOrderController;
use App\Http\Controllers\Api\Waiter\WaiterOrderController;
use App\Http\Controllers\Api\Kitchen\KitchenController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| ZimZim POS API Routes
|--------------------------------------------------------------------------
*/

// =============================================
// AUTH (Public)
// =============================================
Route::prefix('auth')->group(function () {
    Route::post('register', [AuthController::class, 'register']);
    Route::post('login',    [AuthController::class, 'login']);

    Route::middleware('auth:api')->group(function () {
        Route::post('logout',          [AuthController::class, 'logout']);
        Route::post('refresh',         [AuthController::class, 'refresh']);
        Route::get('me',               [AuthController::class, 'me']);
        Route::put('profile',          [AuthController::class, 'updateProfile']);
        Route::put('change-password',  [AuthController::class, 'changePassword']);
    });
});

// =============================================
// PUBLIC - Customer Menu
// =============================================
Route::prefix('public')->group(function () {
    Route::get('restaurants',                  [MenuController::class, 'restaurants']);
    Route::get('restaurants/{restaurant}',     [MenuController::class, 'menu']);
    Route::get('restaurants/{restaurant}/popular', [MenuController::class, 'popular']);
    Route::get('tables/{qrCode}/menu',         [MenuController::class, 'tableMenu'])
        ->name('api.table.qr');
    Route::get('products/{product}',           [MenuController::class, 'product']);
    Route::get('search',                       [MenuController::class, 'search']);
});

// =============================================
// CUSTOMER (Authenticated)
// =============================================
Route::prefix('customer')->middleware(['auth:api', 'role:customer'])->group(function () {
    Route::post('orders',                          [CustomerOrderController::class, 'store']);
    Route::get('orders',                           [CustomerOrderController::class, 'myOrders']);
    Route::get('orders/{order}',                   [CustomerOrderController::class, 'show']);
    Route::post('orders/{order}/cancel',           [CustomerOrderController::class, 'cancel']);
    Route::get('orders/{order}/track',             [CustomerOrderController::class, 'track']);
    Route::post('orders/{order}/review',           [CustomerOrderController::class, 'review']);
});

// =============================================
// ADMIN Panel
// =============================================
Route::prefix('admin')->middleware(['auth:api', 'role:admin,super_admin'])->group(function () {

    // Restaurant
    Route::get('restaurants',               [RestaurantController::class, 'index']);
    Route::post('restaurants',              [RestaurantController::class, 'store']);
    Route::get('restaurants/{restaurant}',  [RestaurantController::class, 'show']);
    Route::put('restaurants/{restaurant}',  [RestaurantController::class, 'update']);
    Route::get('restaurants/{restaurant}/statistics', [RestaurantController::class, 'statistics']);

    // Categories
    Route::apiResource('categories', \App\Http\Controllers\Api\Admin\CategoryController::class);

    // Products
    Route::get('products',                         [ProductController::class, 'index']);
    Route::post('products',                        [ProductController::class, 'store']);
    Route::get('products/{product}',               [ProductController::class, 'show']);
    Route::put('products/{product}',               [ProductController::class, 'update']);
    Route::delete('products/{product}',            [ProductController::class, 'destroy']);
    Route::patch('products/{product}/availability',[ProductController::class, 'toggleAvailability']);
    Route::post('products/sort',                   [ProductController::class, 'bulkUpdateSort']);

    // Tables
    Route::get('tables',                [TableController::class, 'index']);
    Route::post('tables',               [TableController::class, 'store']);
    Route::get('tables/floor-plan',     [TableController::class, 'floorPlan']);
    Route::get('tables/{table}',        [TableController::class, 'show']);
    Route::put('tables/{table}',        [TableController::class, 'update']);
    Route::delete('tables/{table}',     [TableController::class, 'destroy']);
    Route::patch('tables/{table}/status',   [TableController::class, 'updateStatus']);
    Route::post('tables/{table}/qr',        [TableController::class, 'generateQr']);

    // Orders
    Route::get('orders',                         [AdminOrderController::class, 'index']);
    Route::get('orders/live',                    [AdminOrderController::class, 'liveOrders']);
    Route::get('orders/{order}',                 [AdminOrderController::class, 'show']);
    Route::patch('orders/{order}/status',        [AdminOrderController::class, 'updateStatus']);
    Route::patch('orders/{order}/assign-waiter', [AdminOrderController::class, 'assignWaiter']);
    Route::patch('orders/{order}/assign-courier',[AdminOrderController::class, 'assignCourier']);
    Route::patch('orders/{order}/cancel',        [AdminOrderController::class, 'cancel']);

    // Staff
    Route::get('staff',               [StaffController::class, 'index']);
    Route::post('staff',              [StaffController::class, 'store']);
    Route::put('staff/{user}',        [StaffController::class, 'update']);
    Route::delete('staff/{user}',     [StaffController::class, 'destroy']);
    Route::patch('staff/{user}/toggle-active', [StaffController::class, 'toggleActive']);
    Route::get('staff/{user}/shifts', [StaffController::class, 'shiftHistory']);

    // Reports
    Route::get('reports/daily',    [ReportController::class, 'daily']);
    Route::get('reports/monthly',  [ReportController::class, 'monthly']);
    Route::get('reports/shifts',   [ReportController::class, 'shifts']);
    Route::post('shifts/start',    [ReportController::class, 'startShift']);
    Route::post('shifts/end',      [ReportController::class, 'endShift']);
});

// =============================================
// WAITER
// =============================================
Route::prefix('waiter')->middleware(['auth:api', 'role:waiter,cashier'])->group(function () {
    Route::get('orders',                     [WaiterOrderController::class, 'myOrders']);
    Route::get('orders/all',                 [WaiterOrderController::class, 'restaurantOrders']);
    Route::post('orders',                    [WaiterOrderController::class, 'createTableOrder']);
    Route::post('orders/{order}/items',      [WaiterOrderController::class, 'addItems']);
    Route::post('orders/{order}/checkout',   [WaiterOrderController::class, 'checkout']);
    Route::get('tables',                     [WaiterOrderController::class, 'tables']);
});

// =============================================
// KITCHEN (Chef)
// =============================================
Route::prefix('kitchen')->middleware(['auth:api', 'role:chef'])->group(function () {
    Route::get('queue',                          [KitchenController::class, 'queue']);
    Route::post('orders/{order}/start-cooking',  [KitchenController::class, 'startCooking']);
    Route::post('orders/{order}/mark-ready',     [KitchenController::class, 'markReady']);
    Route::post('items/{orderItem}/ready',       [KitchenController::class, 'markItemReady']);
    Route::get('statistics',                     [KitchenController::class, 'statistics']);
});

// =============================================
// COURIER
// =============================================
Route::prefix('courier')->middleware(['auth:api', 'role:courier'])->group(function () {
    Route::get('deliveries', function () {
        $orders = \App\Models\Order::where('courier_id', auth()->id())
            ->whereIn('status', ['ready', 'delivering'])
            ->with(['customer', 'restaurant'])
            ->orderByDesc('created_at')
            ->get();
        return response()->json(['success' => true, 'data' => \App\Http\Resources\OrderResource::collection($orders)]);
    });

    Route::patch('orders/{order}/picked-up', function (\App\Models\Order $order) {
        $order->update(['status' => \App\Enums\OrderStatus::DELIVERING]);
        event(new \App\Events\OrderStatusChanged($order));
        return response()->json(['success' => true, 'message' => 'Zakaz olib ketildi']);
    });

    Route::patch('orders/{order}/delivered', function (\Illuminate\Http\Request $request, \App\Models\Order $order) {
        $order->update([
            'status'       => \App\Enums\OrderStatus::DELIVERED,
            'delivered_at' => now(),
        ]);
        event(new \App\Events\OrderStatusChanged($order));
        return response()->json(['success' => true, 'message' => 'Zakaz yetkazildi']);
    });
});
