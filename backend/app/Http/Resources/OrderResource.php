<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'                => $this->id,
            'order_number'      => $this->order_number,
            'type'              => $this->type->value,
            'type_label'        => $this->type->label(),
            'status'            => $this->status->value,
            'status_label'      => $this->status->label(),
            'status_color'      => $this->status->color(),
            'subtotal'          => (float) $this->subtotal,
            'delivery_fee'      => (float) $this->delivery_fee,
            'discount_amount'   => (float) $this->discount_amount,
            'tax_amount'        => (float) $this->tax_amount,
            'service_charge'    => (float) $this->service_charge,
            'total'             => (float) $this->total,
            'payment_method'    => $this->payment_method?->value,
            'payment_status'    => $this->payment_status?->value,
            'is_paid'           => $this->is_paid,
            'notes'             => $this->notes,
            'delivery_address'  => $this->delivery_address,
            'delivery_latitude' => $this->delivery_latitude,
            'delivery_longitude'=> $this->delivery_longitude,
            'persons_count'     => $this->persons_count,
            'cancelled_at'      => $this->cancelled_at?->toIso8601String(),
            'cancellation_reason' => $this->cancellation_reason,
            'created_at'        => $this->created_at->toIso8601String(),
            'updated_at'        => $this->updated_at->toIso8601String(),
            'customer'          => $this->whenLoaded('customer', fn() => [
                'id'    => $this->customer?->id,
                'name'  => $this->customer?->name,
                'phone' => $this->customer?->phone,
            ]),
            'waiter'            => $this->whenLoaded('waiter', fn() => [
                'id'   => $this->waiter?->id,
                'name' => $this->waiter?->name,
            ]),
            'courier'           => $this->whenLoaded('courier', fn() => [
                'id'    => $this->courier?->id,
                'name'  => $this->courier?->name,
                'phone' => $this->courier?->phone,
            ]),
            'table'             => $this->whenLoaded('table', fn() => $this->table ? [
                'id'     => $this->table->id,
                'number' => $this->table->number,
                'name'   => $this->table->name,
            ] : null),
            'restaurant'        => $this->whenLoaded('restaurant', fn() => [
                'id'   => $this->restaurant->id,
                'name' => $this->restaurant->name,
                'logo' => $this->restaurant->logo,
            ]),
            'items'             => $this->whenLoaded('items', fn() =>
                $this->items->map(fn($item) => [
                    'id'              => $item->id,
                    'product_id'      => $item->product_id,
                    'product_name'    => $item->product_name,
                    'product_image'   => $item->product_image,
                    'quantity'        => $item->quantity,
                    'unit_price'      => (float) $item->unit_price,
                    'modifiers_price' => (float) $item->modifiers_price,
                    'total_price'     => (float) $item->total_price,
                    'notes'           => $item->notes,
                    'is_ready'        => $item->is_ready,
                    'modifiers'       => $item->whenLoaded('modifiers') ?
                        $item->modifiers->map(fn($mod) => [
                            'id'    => $mod->id,
                            'name'  => $mod->modifier_name,
                            'price' => (float) $mod->price,
                        ]) : [],
                ])
            ),
            'status_logs'       => $this->whenLoaded('statusLogs', fn() =>
                $this->statusLogs->map(fn($log) => [
                    'from'       => $log->from_status?->value,
                    'to'         => $log->to_status->value,
                    'to_label'   => $log->to_status->label(),
                    'changed_by' => $log->changedBy?->name,
                    'notes'      => $log->notes,
                    'created_at' => $log->created_at->toIso8601String(),
                ])
            ),
        ];
    }
}
