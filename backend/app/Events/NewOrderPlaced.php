<?php

namespace App\Events;

use App\Models\Order;
use Illuminate\Broadcasting\Channel;
use Illuminate\Broadcasting\InteractsWithSockets;
use Illuminate\Broadcasting\PresenceChannel;
use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class NewOrderPlaced implements ShouldBroadcast
{
    use Dispatchable, InteractsWithSockets, SerializesModels;

    public function __construct(public Order $order)
    {
    }

    public function broadcastOn(): array
    {
        return [
            new PrivateChannel("restaurant.{$this->order->restaurant_id}"),
            new PrivateChannel("kitchen.{$this->order->restaurant_id}"),
        ];
    }

    public function broadcastAs(): string
    {
        return 'new.order';
    }

    public function broadcastWith(): array
    {
        return [
            'order_id'     => $this->order->id,
            'order_number' => $this->order->order_number,
            'type'         => $this->order->type,
            'status'       => $this->order->status,
            'total'        => $this->order->total,
            'items_count'  => $this->order->items()->count(),
            'table'        => $this->order->table ? [
                'id'     => $this->order->table->id,
                'number' => $this->order->table->number,
            ] : null,
            'customer'     => $this->order->customer ? [
                'id'   => $this->order->customer->id,
                'name' => $this->order->customer->name,
            ] : null,
            'created_at'   => $this->order->created_at->toIso8601String(),
        ];
    }
}
