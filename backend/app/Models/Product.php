<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Product extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'restaurant_id',
        'category_id',
        'name_uz',
        'name_ru',
        'name_en',
        'description_uz',
        'description_ru',
        'description_en',
        'price',
        'old_price',
        'image',
        'images',
        'cooking_time_min',
        'calories',
        'weight',
        'weight_unit',
        'is_active',
        'is_available',
        'is_popular',
        'sort_order',
        'barcode',
        'stock_quantity',
        'track_inventory',
    ];

    protected $casts = [
        'price'            => 'decimal:2',
        'old_price'        => 'decimal:2',
        'images'           => 'array',
        'is_active'        => 'boolean',
        'is_available'     => 'boolean',
        'is_popular'       => 'boolean',
        'track_inventory'  => 'boolean',
        'cooking_time_min' => 'integer',
        'calories'         => 'integer',
        'weight'           => 'float',
        'sort_order'       => 'integer',
    ];

    public function restaurant(): BelongsTo
    {
        return $this->belongsTo(Restaurant::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function modifierGroups(): HasMany
    {
        return $this->hasMany(ModifierGroup::class);
    }

    public function orderItems(): HasMany
    {
        return $this->hasMany(OrderItem::class);
    }

    public function getNameAttribute(): string
    {
        $locale = app()->getLocale();
        return $this->{"name_{$locale}"} ?? $this->name_uz ?? $this->name_ru ?? '';
    }

    public function getDescriptionAttribute(): string
    {
        $locale = app()->getLocale();
        return $this->{"description_{$locale}"} ?? $this->description_uz ?? '';
    }

    public function getDiscountPercentAttribute(): float
    {
        if (!$this->old_price || $this->old_price <= $this->price) return 0;
        return round((($this->old_price - $this->price) / $this->old_price) * 100);
    }

    public function scopeActive($query)
    {
        return $query->where('is_active', true)->where('is_available', true);
    }

    public function scopePopular($query)
    {
        return $query->where('is_popular', true);
    }
}
