<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'            => $this->id,
            'name'          => $this->name,
            'phone'         => $this->phone,
            'email'         => $this->email,
            'role'          => $this->role->value,
            'role_label'    => $this->role->label(),
            'avatar'        => $this->avatar ? asset('storage/' . $this->avatar) : null,
            'is_active'     => $this->is_active,
            'restaurant_id' => $this->restaurant_id,
            'restaurant'    => $this->whenLoaded('restaurant', fn() => [
                'id'   => $this->restaurant->id,
                'name' => $this->restaurant->name,
                'logo' => $this->restaurant->logo,
            ]),
            'created_at'    => $this->created_at?->toIso8601String(),
        ];
    }
}
