<?php

use Illuminate\Support\Facades\Broadcast;

// Restaurant channel (admin, waiter, cashier uchun)
Broadcast::channel('restaurant.{restaurantId}', function ($user, $restaurantId) {
    return (int) $user->restaurant_id === (int) $restaurantId &&
        in_array($user->role->value, ['super_admin', 'admin', 'waiter', 'cashier']);
});

// Kitchen channel (oshpaz uchun)
Broadcast::channel('kitchen.{restaurantId}', function ($user, $restaurantId) {
    return (int) $user->restaurant_id === (int) $restaurantId &&
        in_array($user->role->value, ['chef', 'admin', 'super_admin']);
});

// User personal channel (mijoz uchun)
Broadcast::channel('user.{userId}', function ($user, $userId) {
    return (int) $user->id === (int) $userId;
});

// Courier personal channel
Broadcast::channel('courier.{courierId}', function ($user, $courierId) {
    return (int) $user->id === (int) $courierId && $user->role->value === 'courier';
});
