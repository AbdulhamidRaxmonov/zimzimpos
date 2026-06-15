<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Review extends Model
{
    use HasFactory;

    protected $fillable = [
        'restaurant_id',
        'customer_id',
        'order_id',
        'rating',
        'food_rating',
        'service_rating',
        'delivery_rating',
        'comment',
        'is_published',
    ];

    protected $casts = [
        'rating'          => 'float',
        'food_rating'     => 'integer',
        'service_rating'  => 'integer',
        'delivery_rating' => 'integer',
        'is_published'    => 'boolean',
    ];

    public function restaurant(): BelongsTo
    {
        return $this->belongsTo(Restaurant::class);
    }

    public function customer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'customer_id');
    }

    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }
}
