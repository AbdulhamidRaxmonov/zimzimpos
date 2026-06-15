<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PrinterSetting extends Model
{
    protected $fillable = [
        'restaurant_id',
        'name',
        'type',
        'connection_type',
        'ip_address',
        'port',
        'usb_vendor_id',
        'usb_product_id',
        'paper_width',
        'is_active',
        'print_order_receipt',
        'print_kitchen_ticket',
        'assigned_to',
    ];

    protected $casts = [
        'is_active'             => 'boolean',
        'print_order_receipt'   => 'boolean',
        'print_kitchen_ticket'  => 'boolean',
        'port'                  => 'integer',
    ];

    public function restaurant(): BelongsTo
    {
        return $this->belongsTo(Restaurant::class);
    }
}
