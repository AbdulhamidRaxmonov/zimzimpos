<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\ProductResource;
use App\Models\Product;
use App\Models\ModifierGroup;
use App\Models\Modifier;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ProductController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;

        $products = Product::where('restaurant_id', $restaurantId)
            ->with(['category', 'modifierGroups.modifiers'])
            ->when($request->category_id, fn($q) => $q->where('category_id', $request->category_id))
            ->when($request->search, fn($q) => $q->where(function ($q) use ($request) {
                $q->where('name_uz', 'like', "%{$request->search}%")
                  ->orWhere('name_ru', 'like', "%{$request->search}%");
            }))
            ->when($request->is_active !== null, fn($q) => $q->where('is_active', (bool) $request->is_active))
            ->orderBy('sort_order')
            ->paginate($request->per_page ?? 20);

        return response()->json([
            'success' => true,
            'data'    => ProductResource::collection($products),
            'meta'    => [
                'total'        => $products->total(),
                'current_page' => $products->currentPage(),
                'last_page'    => $products->lastPage(),
            ],
        ]);
    }

    public function show(Product $product): JsonResponse
    {
        $product->load(['category', 'modifierGroups.modifiers']);

        return response()->json([
            'success' => true,
            'data'    => new ProductResource($product),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $request->validate([
            'category_id' => 'required|exists:categories,id',
            'name_uz'     => 'required|string|max:200',
            'price'       => 'required|numeric|min:0',
        ]);

        $restaurantId = auth()->user()->restaurant_id;

        $product = Product::create([
            ...$request->only([
                'category_id', 'name_uz', 'name_ru', 'name_en',
                'description_uz', 'description_ru', 'description_en',
                'price', 'old_price', 'image', 'images',
                'cooking_time_min', 'calories', 'weight', 'weight_unit',
                'is_active', 'is_available', 'is_popular', 'sort_order',
                'barcode', 'stock_quantity', 'track_inventory',
            ]),
            'restaurant_id' => $restaurantId,
        ]);

        // Modifikatorlar yaratish
        if ($request->modifier_groups) {
            foreach ($request->modifier_groups as $groupData) {
                $group = $product->modifierGroups()->create([
                    'name_uz'     => $groupData['name_uz'],
                    'name_ru'     => $groupData['name_ru'] ?? null,
                    'is_required' => $groupData['is_required'] ?? false,
                    'is_multiple' => $groupData['is_multiple'] ?? false,
                    'min_select'  => $groupData['min_select'] ?? 0,
                    'max_select'  => $groupData['max_select'] ?? 1,
                ]);

                foreach ($groupData['modifiers'] ?? [] as $modData) {
                    $group->modifiers()->create([
                        'name_uz' => $modData['name_uz'],
                        'name_ru' => $modData['name_ru'] ?? null,
                        'price'   => $modData['price'] ?? 0,
                    ]);
                }
            }
        }

        $product->load(['category', 'modifierGroups.modifiers']);

        return response()->json([
            'success' => true,
            'message' => 'Mahsulot qo\'shildi',
            'data'    => new ProductResource($product),
        ], 201);
    }

    public function update(Request $request, Product $product): JsonResponse
    {
        $product->update($request->only([
            'category_id', 'name_uz', 'name_ru', 'name_en',
            'description_uz', 'description_ru', 'description_en',
            'price', 'old_price', 'image', 'images',
            'cooking_time_min', 'calories', 'weight', 'weight_unit',
            'is_active', 'is_available', 'is_popular', 'sort_order',
            'barcode', 'stock_quantity', 'track_inventory',
        ]));

        return response()->json([
            'success' => true,
            'message' => 'Mahsulot yangilandi',
            'data'    => new ProductResource($product->fresh(['category', 'modifierGroups.modifiers'])),
        ]);
    }

    public function destroy(Product $product): JsonResponse
    {
        $product->delete();

        return response()->json([
            'success' => true,
            'message' => 'Mahsulot o\'chirildi',
        ]);
    }

    public function toggleAvailability(Product $product): JsonResponse
    {
        $product->update(['is_available' => !$product->is_available]);

        return response()->json([
            'success' => true,
            'message' => $product->is_available ? 'Mahsulot mavjud' : 'Mahsulot mavjud emas',
            'data'    => ['is_available' => $product->is_available],
        ]);
    }

    public function bulkUpdateSort(Request $request): JsonResponse
    {
        $request->validate([
            'items'            => 'required|array',
            'items.*.id'       => 'required|exists:products,id',
            'items.*.sort_order' => 'required|integer',
        ]);

        foreach ($request->items as $item) {
            Product::where('id', $item['id'])->update(['sort_order' => $item['sort_order']]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Tartib yangilandi',
        ]);
    }
}
