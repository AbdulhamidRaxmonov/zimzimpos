<?php

namespace App\Http\Controllers\Api\Customer;

use App\Http\Controllers\Controller;
use App\Http\Resources\CategoryResource;
use App\Http\Resources\ProductResource;
use App\Http\Resources\RestaurantResource;
use App\Models\Category;
use App\Models\Product;
use App\Models\Restaurant;
use App\Models\Table;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MenuController extends Controller
{
    /**
     * Barcha faol restoranlar
     */
    public function restaurants(Request $request): JsonResponse
    {
        $restaurants = Restaurant::active()
            ->when($request->city, fn($q) => $q->where('city', $request->city))
            ->when($request->search, fn($q) => $q->where('name', 'like', "%{$request->search}%"))
            ->when($request->delivery, fn($q) => $q->where('is_delivery_available', true))
            ->withCount('reviews')
            ->orderByDesc('rating')
            ->paginate(10);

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

    /**
     * Restoran menyusi
     */
    public function menu(Restaurant $restaurant): JsonResponse
    {
        $categories = Category::where('restaurant_id', $restaurant->id)
            ->active()
            ->rootCategories()
            ->with(['children.products' => fn($q) => $q->active()->orderBy('sort_order'),
                    'products' => fn($q) => $q->active()->orderBy('sort_order')])
            ->orderBy('sort_order')
            ->get();

        return response()->json([
            'success' => true,
            'data'    => [
                'restaurant' => new RestaurantResource($restaurant),
                'categories' => CategoryResource::collection($categories),
            ],
        ]);
    }

    /**
     * QR kod orqali stol menyusi
     */
    public function tableMenu(string $qrCode): JsonResponse
    {
        $table = Table::where('qr_code', $qrCode)->firstOrFail();
        $restaurant = $table->restaurant;

        $categories = Category::where('restaurant_id', $restaurant->id)
            ->active()
            ->rootCategories()
            ->with(['products' => fn($q) => $q->active()->with('modifierGroups.modifiers')->orderBy('sort_order')])
            ->orderBy('sort_order')
            ->get();

        return response()->json([
            'success' => true,
            'data'    => [
                'table'      => [
                    'id'     => $table->id,
                    'number' => $table->number,
                    'name'   => $table->name,
                ],
                'restaurant' => new RestaurantResource($restaurant),
                'categories' => CategoryResource::collection($categories),
            ],
        ]);
    }

    /**
     * Mahsulot tafsilotlari
     */
    public function product(Product $product): JsonResponse
    {
        $product->load(['category', 'modifierGroups.modifiers']);

        return response()->json([
            'success' => true,
            'data'    => new ProductResource($product),
        ]);
    }

    /**
     * Mashhur mahsulotlar
     */
    public function popular(Restaurant $restaurant): JsonResponse
    {
        $products = $restaurant->products()
            ->active()
            ->popular()
            ->with('category')
            ->limit(10)
            ->get();

        return response()->json([
            'success' => true,
            'data'    => ProductResource::collection($products),
        ]);
    }

    /**
     * Qidiruv
     */
    public function search(Request $request): JsonResponse
    {
        $request->validate([
            'q'             => 'required|string|min:2',
            'restaurant_id' => 'required|exists:restaurants,id',
        ]);

        $products = Product::where('restaurant_id', $request->restaurant_id)
            ->active()
            ->where(function ($q) use ($request) {
                $q->where('name_uz', 'like', "%{$request->q}%")
                  ->orWhere('name_ru', 'like', "%{$request->q}%")
                  ->orWhere('description_uz', 'like', "%{$request->q}%");
            })
            ->with('category')
            ->limit(20)
            ->get();

        return response()->json([
            'success' => true,
            'data'    => ProductResource::collection($products),
        ]);
    }
}
