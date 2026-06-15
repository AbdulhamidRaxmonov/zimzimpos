<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ProductResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'               => $this->id,
            'name'             => $this->name_uz,
            'name_uz'          => $this->name_uz,
            'name_ru'          => $this->name_ru,
            'name_en'          => $this->name_en,
            'description'      => $this->description_uz,
            'description_uz'   => $this->description_uz,
            'description_ru'   => $this->description_ru,
            'price'            => (float) $this->price,
            'old_price'        => $this->old_price ? (float) $this->old_price : null,
            'discount_percent' => $this->discount_percent,
            'image'            => $this->image ? asset('storage/' . $this->image) : null,
            'images'           => collect($this->images ?? [])->map(fn($img) => asset('storage/' . $img))->toArray(),
            'cooking_time_min' => $this->cooking_time_min,
            'calories'         => $this->calories,
            'weight'           => $this->weight,
            'weight_unit'      => $this->weight_unit,
            'is_active'        => $this->is_active,
            'is_available'     => $this->is_available,
            'is_popular'       => $this->is_popular,
            'sort_order'       => $this->sort_order,
            'category'         => $this->whenLoaded('category', fn() => [
                'id'   => $this->category->id,
                'name' => $this->category->name_uz,
            ]),
            'modifier_groups'  => $this->whenLoaded('modifierGroups', fn() =>
                $this->modifierGroups->map(fn($group) => [
                    'id'          => $group->id,
                    'name'        => $group->name_uz,
                    'name_uz'     => $group->name_uz,
                    'name_ru'     => $group->name_ru,
                    'is_required' => $group->is_required,
                    'is_multiple' => $group->is_multiple,
                    'min_select'  => $group->min_select,
                    'max_select'  => $group->max_select,
                    'modifiers'   => $group->modifiers->map(fn($mod) => [
                        'id'           => $mod->id,
                        'name'         => $mod->name_uz,
                        'name_uz'      => $mod->name_uz,
                        'name_ru'      => $mod->name_ru,
                        'price'        => (float) $mod->price,
                        'is_available' => $mod->is_available,
                    ]),
                ])
            ),
        ];
    }
}
