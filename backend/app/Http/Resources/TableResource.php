<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class TableResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'           => $this->id,
            'number'       => $this->number,
            'name'         => $this->name ?? "Stol {$this->number}",
            'capacity'     => $this->capacity,
            'status'       => $this->status->value,
            'status_label' => $this->status->label(),
            'status_color' => $this->status->color(),
            'floor'        => $this->floor,
            'section'      => $this->section,
            'qr_code'      => $this->qr_code,
            'qr_url'       => url("/api/tables/{$this->qr_code}/menu"),
            'x_position'   => $this->x_position,
            'y_position'   => $this->y_position,
            'shape'        => $this->shape,
            'is_active'    => $this->is_active,
            'active_order' => $this->whenLoaded('activeOrder', fn() => $this->activeOrder ? [
                'id'           => $this->activeOrder->id,
                'order_number' => $this->activeOrder->order_number,
                'status'       => $this->activeOrder->status->value,
                'total'        => (float) $this->activeOrder->total,
                'items_count'  => $this->activeOrder->items->count(),
                'created_at'   => $this->activeOrder->created_at->toIso8601String(),
            ] : null),
        ];
    }
}
