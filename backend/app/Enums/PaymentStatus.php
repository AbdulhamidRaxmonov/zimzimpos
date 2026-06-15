<?php

namespace App\Enums;

enum PaymentStatus: string
{
    case PENDING   = 'pending';
    case PAID      = 'paid';
    case FAILED    = 'failed';
    case REFUNDED  = 'refunded';

    public function label(): string
    {
        return match($this) {
            self::PENDING  => 'Kutilmoqda',
            self::PAID     => 'To\'langan',
            self::FAILED   => 'Muvaffaqiyatsiz',
            self::REFUNDED => 'Qaytarilgan',
        };
    }
}
