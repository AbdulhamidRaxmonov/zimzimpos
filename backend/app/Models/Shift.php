<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Shift extends Model
{
    use HasFactory;

    protected $fillable = [
        'restaurant_id',
        'user_id',
        'started_at',
        'ended_at',
        'opening_cash',
        'closing_cash',
        'total_orders',
        'total_revenue',
        'total_cash',
        'total_card',
        'notes',
    ];

    protected $casts = [
        'started_at'    => 'datetime',
        'ended_at'      => 'datetime',
        'opening_cash'  => 'decimal:2',
        'closing_cash'  => 'decimal:2',
        'total_revenue' => 'decimal:2',
        'total_cash'    => 'decimal:2',
        'total_card'    => 'decimal:2',
        'total_orders'  => 'integer',
    ];

    public function restaurant(): BelongsTo
    {
        return $this->belongsTo(Restaurant::class);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function isActive(): bool
    {
        return is_null($this->ended_at);
    }

    public function getDurationAttribute(): ?string
    {
        if (!$this->ended_at) return null;
        return $this->started_at->diffForHumans($this->ended_at, true);
    }
}
