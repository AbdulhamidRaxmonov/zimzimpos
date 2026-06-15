<?php

namespace App\Http\Controllers\Api\Customer;

use App\Http\Controllers\Controller;
use App\Http\Resources\OrderResource;
use App\Models\Order;
use App\Models\Product;
use App\Models\Table;
use App\Enums\OrderStatus;
use App\Enums\OrderType;
use App\Events\NewOrderPlaced;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class OrderController extends Controller
{
    /**
     * Zakaz berish
     */
    public function store(Request $request): JsonResponse
    {
        $request->validate([
            'restaurant_id'    => 'required|exists:restaurants,id',
            'type'             => 'required|in:dine_in,takeaway,delivery',
            'items'            => 'required|array|min:1',
            'items.*.product_id'  => 'required|exists:products,id',
            'items.*.quantity'    => 'required|integer|min:1',
            'items.*.modifiers'   => 'nullable|array',
            'items.*.notes'       => 'nullable|string',
            'table_id'         => 'nullable|exists:tables,id',
            'delivery_address' => 'required_if:type,delivery|string',
            'delivery_latitude'  => 'nullable|numeric',
            'delivery_longitude' => 'nullable|numeric',
            'notes'            => 'nullable|string',
            'persons_count'    => 'nullable|integer|min:1',
            'payment_method'   => 'nullable|string',
        ]);

        return DB::transaction(function () use ($request) {
            $order = Order::create([
                'restaurant_id'    => $request->restaurant_id,
                'customer_id'      => auth()->id(),
                'type'             => OrderType::from($request->type),
                'status'           => OrderStatus::PENDING,
                'table_id'         => $request->table_id,
                'notes'            => $request->notes,
                'delivery_address' => $request->delivery_address,
                'delivery_latitude'  => $request->delivery_latitude,
                'delivery_longitude' => $request->delivery_longitude,
                'persons_count'    => $request->persons_count ?? 1,
                'payment_method'   => $request->payment_method,
            ]);

            $subtotal = 0;

            foreach ($request->items as $itemData) {
                $product = Product::findOrFail($itemData['product_id']);

                $modifiersPrice = 0;
                $modifiers = [];

                foreach ($itemData['modifiers'] ?? [] as $modifierId) {
                    $modifier = \App\Models\Modifier::find($modifierId);
                    if ($modifier) {
                        $modifiersPrice += $modifier->price;
                        $modifiers[] = [
                            'modifier_id'   => $modifier->id,
                            'modifier_name' => $modifier->name_uz,
                            'price'         => $modifier->price,
                        ];
                    }
                }

                $unitPrice   = $product->price;
                $totalPrice  = ($unitPrice + $modifiersPrice) * $itemData['quantity'];
                $subtotal   += $totalPrice;

                $orderItem = $order->items()->create([
                    'product_id'      => $product->id,
                    'product_name'    => $product->name_uz,
                    'product_image'   => $product->image,
                    'quantity'        => $itemData['quantity'],
                    'unit_price'      => $unitPrice,
                    'modifiers_price' => $modifiersPrice,
                    'total_price'     => $totalPrice,
                    'notes'           => $itemData['notes'] ?? null,
                ]);

                foreach ($modifiers as $mod) {
                    $orderItem->modifiers()->create($mod);
                }
            }

            $restaurant = $order->restaurant;
            $deliveryFee = $request->type === 'delivery' ? $restaurant->delivery_fee : 0;
            $taxAmount   = $subtotal * ($restaurant->tax_percent / 100);
            $serviceCharge = $subtotal * ($restaurant->service_charge_percent / 100);

            $order->update([
                'subtotal'       => $subtotal,
                'delivery_fee'   => $deliveryFee,
                'tax_amount'     => $taxAmount,
                'service_charge' => $serviceCharge,
                'total'          => $subtotal + $deliveryFee + $taxAmount + $serviceCharge,
            ]);

            // Stol holati yangilash
            if ($request->table_id) {
                Table::where('id', $request->table_id)
                    ->update(['status' => 'occupied']);
            }

            // Status log
            $order->statusLogs()->create([
                'from_status' => null,
                'to_status'   => OrderStatus::PENDING,
                'changed_by'  => auth()->id(),
            ]);

            // Real-time event
            event(new NewOrderPlaced($order));

            $order->load(['items.product', 'items.modifiers', 'restaurant', 'table']);

            return response()->json([
                'success' => true,
                'message' => 'Zakazingiz qabul qilindi!',
                'data'    => new OrderResource($order),
            ], 201);
        });
    }

    /**
     * Mening zakazlarim
     */
    public function myOrders(Request $request): JsonResponse
    {
        $orders = Order::where('customer_id', auth()->id())
            ->with(['restaurant', 'items.product', 'table'])
            ->when($request->status, fn($q) => $q->where('status', $request->status))
            ->orderByDesc('created_at')
            ->paginate(10);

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

    /**
     * Zakaz tafsilotlari
     */
    public function show(Order $order): JsonResponse
    {
        abort_unless($order->customer_id === auth()->id(), 403, 'Ruxsat yo\'q');

        $order->load([
            'restaurant', 'table', 'waiter', 'courier',
            'items.product', 'items.modifiers',
            'statusLogs', 'payment',
        ]);

        return response()->json([
            'success' => true,
            'data'    => new OrderResource($order),
        ]);
    }

    /**
     * Zakazni bekor qilish
     */
    public function cancel(Request $request, Order $order): JsonResponse
    {
        abort_unless($order->customer_id === auth()->id(), 403);

        if (!$order->canBeCancelled()) {
            return response()->json([
                'success' => false,
                'message' => 'Bu zakazni bekor qilib bo\'lmaydi',
            ], 422);
        }

        $order->update([
            'status'              => OrderStatus::CANCELLED,
            'cancelled_at'        => now(),
            'cancellation_reason' => $request->reason ?? 'Mijoz tomonidan bekor qilingan',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Zakaz bekor qilindi',
        ]);
    }

    /**
     * Zakaz holatini kuzatish
     */
    public function track(Order $order): JsonResponse
    {
        abort_unless($order->customer_id === auth()->id(), 403);

        $order->load(['statusLogs', 'courier']);

        return response()->json([
            'success' => true,
            'data'    => [
                'order_number' => $order->order_number,
                'status'       => $order->status,
                'status_label' => $order->status->label(),
                'status_color' => $order->status->color(),
                'created_at'   => $order->created_at,
                'status_logs'  => $order->statusLogs,
                'courier'      => $order->courier ? [
                    'name'   => $order->courier->name,
                    'phone'  => $order->courier->phone,
                    'avatar' => $order->courier->avatar,
                ] : null,
            ],
        ]);
    }

    /**
     * Izoh qoldirish
     */
    public function review(Request $request, Order $order): JsonResponse
    {
        abort_unless($order->customer_id === auth()->id(), 403);
        abort_unless($order->status === OrderStatus::COMPLETED, 422, 'Zakaz yakunlanmagan');

        $request->validate([
            'rating'          => 'required|numeric|min:1|max:5',
            'food_rating'     => 'nullable|integer|min:1|max:5',
            'service_rating'  => 'nullable|integer|min:1|max:5',
            'delivery_rating' => 'nullable|integer|min:1|max:5',
            'comment'         => 'nullable|string|max:500',
        ]);

        $review = $order->review()->updateOrCreate(
            ['order_id' => $order->id],
            [
                'restaurant_id'  => $order->restaurant_id,
                'customer_id'    => auth()->id(),
                'rating'         => $request->rating,
                'food_rating'    => $request->food_rating,
                'service_rating' => $request->service_rating,
                'delivery_rating'=> $request->delivery_rating,
                'comment'        => $request->comment,
            ]
        );

        // Restoran reytingini yangilash
        $restaurant = $order->restaurant;
        $avgRating = $restaurant->reviews()->avg('rating');
        $restaurant->update([
            'rating'        => round($avgRating, 1),
            'reviews_count' => $restaurant->reviews()->count(),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Rahmat! Izohingiz qabul qilindi',
            'data'    => $review,
        ]);
    }
}
