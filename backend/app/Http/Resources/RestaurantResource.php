<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class RestaurantResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'                     => $this->id,
            'name'                   => $this->name,
            'slug'                   => $this->slug,
            'description'            => $this->description,
            'logo'                   => $this->logo ? asset('storage/' . $this->logo) : null,
            'banner'                 => $this->banner ? asset('storage/' . $this->banner) : null,
            'phone'                  => $this->phone,
            'address'                => $this->address,
            'city'                   => $this->city,
            'latitude'               => $this->latitude,
            'longitude'              => $this->longitude,
            'working_hours'          => $this->working_hours,
            'is_open_now'            => $this->isOpenNow(),
            'is_active'              => $this->is_active,
            'is_delivery_available'  => $this->is_delivery_available,
            'delivery_fee'           => $this->delivery_fee,
            'min_order_amount'       => $this->min_order_amount,
            'delivery_radius_km'     => $this->delivery_radius_km,
            'currency'               => $this->currency,
            'tax_percent'            => $this->tax_percent,
            'service_charge_percent' => $this->service_charge_percent,
            'rating'                 => $this->rating,
            'reviews_count'          => $this->reviews_count,
            'orders_count'           => $this->whenCounted('orders'),
            'products_count'         => $this->whenCounted('products'),
            'tables_count'           => $this->whenCounted('tables'),
            'created_at'             => $this->created_at?->toIso8601String(),
        ];
    }
}
