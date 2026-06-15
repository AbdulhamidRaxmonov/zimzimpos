<?php

namespace App\Models;

use App\Enums\OrderStatus;
use App\Enums\OrderType;
use App\Enums\PaymentMethod;
use App\Enums\PaymentStatus;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Order extends Model
{
    use HasFactory;

    protected $fillable = [
        'order_number',
        'restaurant_id',
        'customer_id',
        'waiter_id',
        'courier_id',
        'table_id',
        'type',
        'status',
        'subtotal',
        'delivery_fee',
        'discount_amount',
        'tax_amount',
        'service_charge',
        'total',
        'payment_method',
        'payment_status',
        'payment_transaction_id',
        'notes',
        'delivery_address',
        'delivery_latitude',
        'delivery_longitude',
        'estimated_delivery_time',
        'delivered_at',
        'cancelled_at',
        'cancellation_reason',
        'persons_count',
        'is_paid',
    ];

    protected $casts = [
        'type'              => OrderType::class,
        'status'            => OrderStatus::class,
        'payment_method'    => PaymentMethod::class,
        'payment_status'    => PaymentStatus::class,
        'subtotal'          => 'decimal:2',
        'delivery_fee'      => 'decimal:2',
        'discount_amount'   => 'decimal:2',
        'tax_amount'        => 'decimal:2',
        'service_charge'    => 'decimal:2',
        'total'             => 'decimal:2',
        'is_paid'           => 'boolean',
        'delivery_latitude' => 'float',
        'delivery_longitude'=> 'float',
        'delivered_at'      => 'datetime',
        'cancelled_at'      => 'datetime',
    ];

    protected static function booted(): void
    {
        static::creating(function (Order $order) {
            $order->order_number = static::generateOrderNumber();
        });
    }

    private static function generateOrderNumber(): string
    {
        $prefix = 'ZZ';
        $date = now()->format('ymd');
        $last = static::whereDate('created_at', today())->count() + 1;
        return $prefix . $date . str_pad($last, 4, '0', STR_PAD_LEFT);
    }

    // Relations
    public function restaurant(): BelongsTo
    {
        return $this->belongsTo(Restaurant::class);
    }

    public function customer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'customer_id');
    }

    public function waiter(): BelongsTo
    {
        return $this->belongsTo(User::class, 'waiter_id');
    }

    public function courier(): BelongsTo
    {
        return $this->belongsTo(User::class, 'courier_id');
    }

    public function table(): BelongsTo
    {
        return $this->belongsTo(Table::class);
    }

    public function items(): HasMany
    {
        return $this->hasMany(OrderItem::class);
    }

    public function payment(): HasOne
    {
        return $this->hasOne(Payment::class);
    }

    public function statusLogs(): HasMany
    {
        return $this->hasMany(OrderStatusLog::class);
    }

    public function review(): HasOne
    {
        return $this->hasOne(Review::class);
    }

    // Scopes
    public function scopeActive($query)
    {
        return $query->whereNotIn('status', ['completed', 'cancelled']);
    }

    public function scopeForRestaurant($query, int $restaurantId)
    {
        return $query->where('restaurant_id', $restaurantId);
    }

    public function scopeToday($query)
    {
        return $query->whereDate('created_at', today());
    }

    // Helpers
    public function canBeCancelled(): bool
    {
        return in_array($this->status, [OrderStatus::PENDING, OrderStatus::CONFIRMED]);
    }

    public function calculateTotal(): void
    {
        $this->subtotal = $this->items->sum(function ($item) {
            return $item->total_price;
        });

        $restaurant = $this->restaurant;
        $this->tax_amount = $this->subtotal * ($restaurant->tax_percent / 100);
        $this->service_charge = $this->subtotal * ($restaurant->service_charge_percent / 100);
        $this->total = $this->subtotal + $this->tax_amount + $this->service_charge + $this->delivery_fee - $this->discount_amount;
        $this->save();
    }
}
