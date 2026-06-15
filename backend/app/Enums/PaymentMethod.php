<?php

namespace App\Enums;

enum PaymentMethod: string
{
    case CASH       = 'cash';
    case PAYME      = 'payme';
    case CLICK      = 'click';
    case UZUM       = 'uzum';
    case CARD       = 'card';

    public function label(): string
    {
        return match($this) {
            self::CASH   => 'Naqd pul',
            self::PAYME  => 'Payme',
            self::CLICK  => 'Click',
            self::UZUM   => 'Uzum Bank',
            self::CARD   => 'Karta',
        };
    }
}
