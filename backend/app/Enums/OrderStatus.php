<?php

namespace App\Enums;

enum OrderStatus: string
{
    case PENDING    = 'pending';      // Yangi zakaz - kutilmoqda
    case CONFIRMED  = 'confirmed';    // Tasdiqlangan
    case COOKING    = 'cooking';      // Tayyorlanmoqda
    case READY      = 'ready';        // Tayyor
    case DELIVERING = 'delivering';   // Yetkazilmoqda
    case DELIVERED  = 'delivered';    // Yetkazildi
    case SERVING    = 'serving';      // Stol uchun - xizmat ko'rsatilmoqda
    case COMPLETED  = 'completed';    // Yakunlangan
    case CANCELLED  = 'cancelled';    // Bekor qilingan

    public function label(): string
    {
        return match($this) {
            self::PENDING    => 'Kutilmoqda',
            self::CONFIRMED  => 'Tasdiqlangan',
            self::COOKING    => 'Tayyorlanmoqda',
            self::READY      => 'Tayyor',
            self::DELIVERING => 'Yetkazilmoqda',
            self::DELIVERED  => 'Yetkazildi',
            self::SERVING    => 'Xizmat ko\'rsatilmoqda',
            self::COMPLETED  => 'Yakunlangan',
            self::CANCELLED  => 'Bekor qilingan',
        };
    }

    public function color(): string
    {
        return match($this) {
            self::PENDING    => '#FFA500',
            self::CONFIRMED  => '#2196F3',
            self::COOKING    => '#FF5722',
            self::READY      => '#4CAF50',
            self::DELIVERING => '#9C27B0',
            self::DELIVERED  => '#00BCD4',
            self::SERVING    => '#795548',
            self::COMPLETED  => '#4CAF50',
            self::CANCELLED  => '#F44336',
        };
    }

    public function nextStatus(): ?self
    {
        return match($this) {
            self::PENDING    => self::CONFIRMED,
            self::CONFIRMED  => self::COOKING,
            self::COOKING    => self::READY,
            self::READY      => self::DELIVERING,
            self::DELIVERING => self::DELIVERED,
            self::DELIVERED  => self::COMPLETED,
            default          => null,
        };
    }
}
