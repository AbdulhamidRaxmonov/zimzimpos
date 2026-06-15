<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CategoryResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'         => $this->id,
            'name'       => $this->name_uz,
            'name_uz'    => $this->name_uz,
            'name_ru'    => $this->name_ru,
            'name_en'    => $this->name_en,
            'image'      => $this->image ? asset('storage/' . $this->image) : null,
            'sort_order' => $this->sort_order,
            'is_active'  => $this->is_active,
            'parent_id'  => $this->parent_id,
            'children'   => CategoryResource::collection($this->whenLoaded('children')),
            'products'   => ProductResource::collection($this->whenLoaded('products')),
        ];
    }
}
