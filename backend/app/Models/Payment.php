<?php

namespace App\Models;

use App\Enums\PaymentMethod;
use App\Enums\PaymentStatus;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Payment extends Model
{
    use HasFactory;

    protected $fillable = [
        'order_id',
        'restaurant_id',
        'amount',
        'method',
        'status',
        'transaction_id',
        'external_id',
        'paid_at',
        'provider_response',
        'cashier_id',
    ];

    protected $casts = [
        'amount'            => 'decimal:2',
        'method'            => PaymentMethod::class,
        'status'            => PaymentStatus::class,
        'paid_at'           => 'datetime',
        'provider_response' => 'array',
    ];

    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }

    public function restaurant(): BelongsTo
    {
        return $this->belongsTo(Restaurant::class);
    }

    public function cashier(): BelongsTo
    {
        return $this->belongsTo(User::class, 'cashier_id');
    }

    public function isPaid(): bool
    {
        return $this->status === PaymentStatus::PAID;
    }
}
