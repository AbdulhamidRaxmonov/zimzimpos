<?php

namespace App\Enums;

enum OrderType: string
{
    case DINE_IN  = 'dine_in';    // Restoranda eyish
    case TAKEAWAY = 'takeaway';   // Olib ketish
    case DELIVERY = 'delivery';   // Yetkazib berish

    public function label(): string
    {
        return match($this) {
            self::DINE_IN  => 'Restoranda eyish',
            self::TAKEAWAY => 'Olib ketish',
            self::DELIVERY => 'Yetkazib berish',
        };
    }
}
