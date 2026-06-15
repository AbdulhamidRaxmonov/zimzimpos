<?php

namespace App\Http\Controllers\Api\Waiter;

use App\Http\Controllers\Controller;
use App\Http\Resources\OrderResource;
use App\Http\Resources\TableResource;
use App\Models\Order;
use App\Models\Table;
use App\Models\Product;
use App\Enums\OrderStatus;
use App\Enums\OrderType;
use App\Events\OrderStatusChanged;
use App\Events\NewOrderPlaced;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class WaiterOrderController extends Controller
{
    /**
     * Mening zakazlarim (ofitsiant)
     */
    public function myOrders(): JsonResponse
    {
        $orders = Order::where('waiter_id', auth()->id())
            ->whereNotIn('status', ['completed', 'cancelled'])
            ->with(['customer', 'table', 'items.product'])
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'success' => true,
            'data'    => OrderResource::collection($orders),
        ]);
    }

    /**
     * Restoran zakazlari (ofitsiant uchun)
     */
    public function restaurantOrders(): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;

        $orders = Order::where('restaurant_id', $restaurantId)
            ->whereNotIn('status', ['completed', 'cancelled'])
            ->with(['customer', 'table', 'items.product', 'waiter'])
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'success' => true,
            'data'    => OrderResource::collection($orders),
        ]);
    }

    /**
     * Stol uchun zakaz yaratish
     */
    public function createTableOrder(Request $request): JsonResponse
    {
        $request->validate([
            'table_id'    => 'required|exists:tables,id',
            'items'       => 'required|array|min:1',
            'items.*.product_id' => 'required|exists:products,id',
            'items.*.quantity'   => 'required|integer|min:1',
            'items.*.modifiers'  => 'nullable|array',
            'items.*.notes'      => 'nullable|string',
            'persons_count' => 'nullable|integer|min:1',
            'notes'         => 'nullable|string',
        ]);

        return DB::transaction(function () use ($request) {
            $waiter = auth()->user();
            $table  = Table::findOrFail($request->table_id);

            $order = Order::create([
                'restaurant_id' => $waiter->restaurant_id,
                'waiter_id'     => $waiter->id,
                'table_id'      => $table->id,
                'type'          => OrderType::DINE_IN,
                'status'        => OrderStatus::CONFIRMED,
                'notes'         => $request->notes,
                'persons_count' => $request->persons_count ?? 1,
            ]);

            $subtotal = 0;

            foreach ($request->items as $itemData) {
                $product = Product::findOrFail($itemData['product_id']);
                $modifiersPrice = 0;

                foreach ($itemData['modifiers'] ?? [] as $modId) {
                    $mod = \App\Models\Modifier::find($modId);
                    if ($mod) {
                        $modifiersPrice += $mod->price;
                        $order->items()->latest()->first()?->modifiers()->create([
                            'modifier_id'   => $mod->id,
                            'modifier_name' => $mod->name_uz,
                            'price'         => $mod->price,
                        ]);
                    }
                }

                $unitPrice  = $product->price;
                $totalPrice = ($unitPrice + $modifiersPrice) * $itemData['quantity'];
                $subtotal  += $totalPrice;

                $order->items()->create([
                    'product_id'      => $product->id,
                    'product_name'    => $product->name_uz,
                    'product_image'   => $product->image,
                    'quantity'        => $itemData['quantity'],
                    'unit_price'      => $unitPrice,
                    'modifiers_price' => $modifiersPrice,
                    'total_price'     => $totalPrice,
                    'notes'           => $itemData['notes'] ?? null,
                ]);
            }

            $restaurant = $order->restaurant;
            $order->update([
                'subtotal' => $subtotal,
                'tax_amount' => $subtotal * ($restaurant->tax_percent / 100),
                'service_charge' => $subtotal * ($restaurant->service_charge_percent / 100),
                'total' => $subtotal * (1 + $restaurant->tax_percent / 100 + $restaurant->service_charge_percent / 100),
            ]);

            $table->update(['status' => 'occupied']);

            event(new NewOrderPlaced($order));

            $order->load(['items.product', 'table']);

            return response()->json([
                'success' => true,
                'message' => 'Zakaz yaratildi va oshpazga yuborildi',
                'data'    => new OrderResource($order),
            ], 201);
        });
    }

    /**
     * Zakazga mahsulot qo'shish
     */
    public function addItems(Request $request, Order $order): JsonResponse
    {
        $request->validate([
            'items'                 => 'required|array',
            'items.*.product_id'    => 'required|exists:products,id',
            'items.*.quantity'      => 'required|integer|min:1',
        ]);

        $subtotal = 0;

        foreach ($request->items as $itemData) {
            $product    = Product::findOrFail($itemData['product_id']);
            $totalPrice = $product->price * $itemData['quantity'];
            $subtotal  += $totalPrice;

            $order->items()->create([
                'product_id'    => $product->id,
                'product_name'  => $product->name_uz,
                'product_image' => $product->image,
                'quantity'      => $itemData['quantity'],
                'unit_price'    => $product->price,
                'total_price'   => $totalPrice,
                'notes'         => $itemData['notes'] ?? null,
            ]);
        }

        $order->calculateTotal();
        event(new OrderStatusChanged($order));

        return response()->json([
            'success' => true,
            'message' => 'Mahsulotlar qo\'shildi',
            'data'    => new OrderResource($order->fresh(['items.product'])),
        ]);
    }

    /**
     * Zakazni yopish (to'lov)
     */
    public function checkout(Request $request, Order $order): JsonResponse
    {
        $request->validate([
            'payment_method' => 'required|in:cash,payme,click,uzum,card',
        ]);

        $order->update([
            'payment_method' => $request->payment_method,
            'payment_status' => 'paid',
            'is_paid'        => true,
            'status'         => OrderStatus::COMPLETED,
        ]);

        $order->payment()->create([
            'restaurant_id' => $order->restaurant_id,
            'amount'        => $order->total,
            'method'        => $request->payment_method,
            'status'        => 'paid',
            'paid_at'       => now(),
            'cashier_id'    => auth()->id(),
        ]);

        // Stolni bo'sh qilish
        if ($order->table_id) {
            $order->table->update(['status' => 'cleaning']);
        }

        event(new OrderStatusChanged($order));

        return response()->json([
            'success' => true,
            'message' => 'To\'lov qabul qilindi. Zakaz yakunlandi',
            'data'    => new OrderResource($order),
        ]);
    }

    /**
     * Stol manzarasini ko'rish
     */
    public function tables(): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;

        $tables = Table::where('restaurant_id', $restaurantId)
            ->where('is_active', true)
            ->with(['activeOrder.items'])
            ->orderBy('number')
            ->get();

        return response()->json([
            'success' => true,
            'data'    => TableResource::collection($tables),
        ]);
    }
}
