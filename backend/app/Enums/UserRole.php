<?php

namespace App\Enums;

enum UserRole: string
{
    case SUPER_ADMIN = 'super_admin';
    case ADMIN       = 'admin';
    case WAITER      = 'waiter';
    case CHEF        = 'chef';
    case COURIER     = 'courier';
    case CASHIER     = 'cashier';
    case CUSTOMER    = 'customer';

    public function label(): string
    {
        return match($this) {
            self::SUPER_ADMIN => 'Super Admin',
            self::ADMIN       => 'Admin',
            self::WAITER      => 'Ofitsiant',
            self::CHEF        => 'Oshpaz',
            self::COURIER     => 'Kuryer',
            self::CASHIER     => 'Kassir',
            self::CUSTOMER    => 'Mijoz',
        };
    }

    public static function staffRoles(): array
    {
        return [
            self::WAITER->value,
            self::CHEF->value,
            self::COURIER->value,
            self::CASHIER->value,
        ];
    }
}
