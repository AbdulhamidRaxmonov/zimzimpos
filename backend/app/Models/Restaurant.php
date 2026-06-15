<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Restaurant extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'name',
        'slug',
        'description',
        'logo',
        'banner',
        'phone',
        'address',
        'latitude',
        'longitude',
        'city',
        'working_hours',
        'is_active',
        'is_delivery_available',
        'delivery_fee',
        'min_order_amount',
        'delivery_radius_km',
        'currency',
        'tax_percent',
        'service_charge_percent',
        'telegram_bot_token',
        'telegram_chat_id',
        'rating',
        'reviews_count',
        'payme_merchant_id',
        'click_merchant_id',
    ];

    protected $casts = [
        'working_hours'            => 'array',
        'is_active'                => 'boolean',
        'is_delivery_available'    => 'boolean',
        'delivery_fee'             => 'decimal:2',
        'min_order_amount'         => 'decimal:2',
        'delivery_radius_km'       => 'float',
        'tax_percent'              => 'float',
        'service_charge_percent'   => 'float',
        'latitude'                 => 'float',
        'longitude'                => 'float',
        'rating'                   => 'float',
    ];

    // Relations
    public function users(): HasMany
    {
        return $this->hasMany(User::class);
    }

    public function categories(): HasMany
    {
        return $this->hasMany(Category::class);
    }

    public function products(): HasMany
    {
        return $this->hasMany(Product::class);
    }

    public function tables(): HasMany
    {
        return $this->hasMany(Table::class);
    }

    public function orders(): HasMany
    {
        return $this->hasMany(Order::class);
    }

    public function shifts(): HasMany
    {
        return $this->hasMany(Shift::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(Review::class);
    }

    public function printerSettings(): HasMany
    {
        return $this->hasMany(PrinterSetting::class);
    }

    // Scopes
    public function scopeActive($query)
    {
        return $query->where('is_active', true);
    }

    // Helper
    public function isOpenNow(): bool
    {
        if (!$this->working_hours) return true;

        $day = strtolower(now()->format('l'));
        $currentTime = now()->format('H:i');

        $hours = $this->working_hours[$day] ?? null;
        if (!$hours || !($hours['is_open'] ?? false)) return false;

        return $currentTime >= $hours['open'] && $currentTime <= $hours['close'];
    }
}
