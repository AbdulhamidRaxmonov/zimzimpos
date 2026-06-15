<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\CategoryResource;
use App\Models\Category;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CategoryController extends Controller
{
    public function index(): JsonResponse
    {
        $restaurantId = auth()->user()->restaurant_id;

        $categories = Category::where('restaurant_id', $restaurantId)
            ->rootCategories()
            ->with(['children', 'products'])
            ->withCount('products')
            ->orderBy('sort_order')
            ->get();

        return response()->json([
            'success' => true,
            'data'    => CategoryResource::collection($categories),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $request->validate([
            'name_uz' => 'required|string|max:100',
        ]);

        $category = Category::create([
            ...$request->only(['name_uz', 'name_ru', 'name_en', 'image', 'sort_order', 'parent_id']),
            'restaurant_id' => auth()->user()->restaurant_id,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Kategoriya qo\'shildi',
            'data'    => new CategoryResource($category),
        ], 201);
    }

    public function update(Request $request, Category $category): JsonResponse
    {
        $category->update($request->only(['name_uz', 'name_ru', 'name_en', 'image', 'sort_order', 'is_active']));

        return response()->json([
            'success' => true,
            'message' => 'Kategoriya yangilandi',
            'data'    => new CategoryResource($category),
        ]);
    }

    public function destroy(Category $category): JsonResponse
    {
        if ($category->products()->count() > 0) {
            return response()->json([
                'success' => false,
                'message' => 'Bu kategoriyada mahsulotlar bor. Avval mahsulotlarni o\'chiring',
            ], 422);
        }

        $category->delete();

        return response()->json([
            'success' => true,
            'message' => 'Kategoriya o\'chirildi',
        ]);
    }

    public function show(Category $category): JsonResponse
    {
        $category->load(['children', 'products']);
        return response()->json(['success' => true, 'data' => new CategoryResource($category)]);
    }
}
