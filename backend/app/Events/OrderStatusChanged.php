<?php

namespace App\Events;

use App\Models\Order;
use Illuminate\Broadcasting\Channel;
use Illuminate\Broadcasting\InteractsWithSockets;
use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class OrderStatusChanged implements ShouldBroadcast
{
    use Dispatchable, InteractsWithSockets, SerializesModels;

    public function __construct(public Order $order)
    {
    }

    public function broadcastOn(): array
    {
        $channels = [
            new PrivateChannel("restaurant.{$this->order->restaurant_id}"),
        ];

        // Mijozga xabar
        if ($this->order->customer_id) {
            $channels[] = new PrivateChannel("user.{$this->order->customer_id}");
        }

        // Oshpazga xabar
        if (in_array($this->order->status->value, ['confirmed', 'cooking'])) {
            $channels[] = new PrivateChannel("kitchen.{$this->order->restaurant_id}");
        }

        // Kuryerga xabar
        if ($this->order->courier_id && $this->order->status->value === 'ready') {
            $channels[] = new PrivateChannel("courier.{$this->order->courier_id}");
        }

        return $channels;
    }

    public function broadcastAs(): string
    {
        return 'order.status.changed';
    }

    public function broadcastWith(): array
    {
        return [
            'order_id'     => $this->order->id,
            'order_number' => $this->order->order_number,
            'status'       => $this->order->status->value,
            'status_label' => $this->order->status->label(),
            'status_color' => $this->order->status->color(),
            'updated_at'   => $this->order->updated_at->toIso8601String(),
        ];
    }
}
