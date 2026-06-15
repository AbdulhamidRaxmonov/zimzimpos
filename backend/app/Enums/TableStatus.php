<?php

namespace App\Enums;

enum TableStatus: string
{
    case AVAILABLE = 'available';   // Bo'sh
    case OCCUPIED  = 'occupied';    // Band
    case RESERVED  = 'reserved';    // Bron qilingan
    case CLEANING  = 'cleaning';    // Tozalanmoqda

    public function label(): string
    {
        return match($this) {
            self::AVAILABLE => 'Bo\'sh',
            self::OCCUPIED  => 'Band',
            self::RESERVED  => 'Bron qilingan',
            self::CLEANING  => 'Tozalanmoqda',
        };
    }

    public function color(): string
    {
        return match($this) {
            self::AVAILABLE => '#4CAF50',
            self::OCCUPIED  => '#F44336',
            self::RESERVED  => '#FF9800',
            self::CLEANING  => '#2196F3',
        };
    }
}
