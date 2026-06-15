<?php

namespace App\Models;

use App\Enums\TableStatus;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Table extends Model
{
    use HasFactory;

    protected $fillable = [
        'restaurant_id',
        'number',
        'name',
        'capacity',
        'status',
        'floor',
        'section',
        'qr_code',
        'x_position',
        'y_position',
        'shape',
        'is_active',
    ];

    protected $casts = [
        'capacity'   => 'integer',
        'status'     => TableStatus::class,
        'floor'      => 'integer',
        'x_position' => 'float',
        'y_position' => 'float',
        'is_active'  => 'boolean',
    ];

    public function restaurant(): BelongsTo
    {
        return $this->belongsTo(Restaurant::class);
    }

    public function orders(): HasMany
    {
        return $this->hasMany(Order::class);
    }

    public function activeOrder(): HasOne
    {
        return $this->hasOne(Order::class)
            ->whereNotIn('status', ['completed', 'cancelled'])
            ->latest();
    }

    public function reservations(): HasMany
    {
        return $this->hasMany(Reservation::class);
    }

    public function isAvailable(): bool
    {
        return $this->status === TableStatus::AVAILABLE;
    }

    public function getQrCodeUrlAttribute(): string
    {
        return route('api.table.qr', $this->qr_code);
    }

    public function scopeActive($query)
    {
        return $query->where('is_active', true);
    }
}
