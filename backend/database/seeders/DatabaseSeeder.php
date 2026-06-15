<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Modifier;
use App\Models\ModifierGroup;
use App\Models\Product;
use App\Models\Restaurant;
use App\Models\Table;
use App\Models\User;
use App\Enums\UserRole;
use App\Enums\TableStatus;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // Super Admin
        $superAdmin = User::create([
            'name'     => 'Super Admin',
            'phone'    => '+998901234567',
            'email'    => 'admin@zimzim.uz',
            'password' => Hash::make('Admin123!'),
            'role'     => UserRole::SUPER_ADMIN,
            'is_active'=> true,
        ]);

        // Restaurant yaratish
        $restaurant = Restaurant::create([
            'name'        => 'ZimZim Restaurant',
            'slug'        => 'zimzim-restaurant',
            'description' => 'O\'zbek va Evropa taomlari',
            'phone'       => '+998712345678',
            'address'     => 'Toshkent sh., Mirzo Ulugbek tumani, Amir Temur ko\'chasi, 108',
            'city'        => 'Toshkent',
            'latitude'    => 41.2995,
            'longitude'   => 69.2401,
            'working_hours' => [
                'monday'    => ['is_open' => true, 'open' => '09:00', 'close' => '23:00'],
                'tuesday'   => ['is_open' => true, 'open' => '09:00', 'close' => '23:00'],
                'wednesday' => ['is_open' => true, 'open' => '09:00', 'close' => '23:00'],
                'thursday'  => ['is_open' => true, 'open' => '09:00', 'close' => '23:00'],
                'friday'    => ['is_open' => true, 'open' => '09:00', 'close' => '23:00'],
                'saturday'  => ['is_open' => true, 'open' => '10:00', 'close' => '00:00'],
                'sunday'    => ['is_open' => true, 'open' => '10:00', 'close' => '23:00'],
            ],
            'is_delivery_available'  => true,
            'delivery_fee'           => 15000,
            'min_order_amount'       => 50000,
            'delivery_radius_km'     => 10,
            'currency'               => 'UZS',
            'tax_percent'            => 0,
            'service_charge_percent' => 0,
        ]);

        // Admin
        $admin = User::create([
            'name'          => 'Restaurant Admin',
            'phone'         => '+998901111111',
            'password'      => Hash::make('Admin123!'),
            'role'          => UserRole::ADMIN,
            'restaurant_id' => $restaurant->id,
            'is_active'     => true,
        ]);

        // Xodimlar
        User::create([
            'name'          => 'Ahmadjon Ofitsiant',
            'phone'         => '+998902222222',
            'password'      => Hash::make('pass123'),
            'role'          => UserRole::WAITER,
            'restaurant_id' => $restaurant->id,
            'is_active'     => true,
        ]);

        User::create([
            'name'          => 'Bobur Oshpaz',
            'phone'         => '+998903333333',
            'password'      => Hash::make('pass123'),
            'role'          => UserRole::CHEF,
            'restaurant_id' => $restaurant->id,
            'is_active'     => true,
        ]);

        User::create([
            'name'          => 'Sardor Kuryer',
            'phone'         => '+998904444444',
            'password'      => Hash::make('pass123'),
            'role'          => UserRole::COURIER,
            'restaurant_id' => $restaurant->id,
            'is_active'     => true,
        ]);

        // Mijoz
        User::create([
            'name'     => 'Test Mijoz',
            'phone'    => '+998905555555',
            'password' => Hash::make('pass123'),
            'role'     => UserRole::CUSTOMER,
            'is_active'=> true,
        ]);

        // Kategoriyalar
        $categories = [
            ['name_uz' => 'Sovuq ichimliklar', 'name_ru' => 'Холодные напитки', 'sort_order' => 1],
            ['name_uz' => 'Issiq ichimliklar',  'name_ru' => 'Горячие напитки',  'sort_order' => 2],
            ['name_uz' => 'Salatlar',            'name_ru' => 'Салаты',           'sort_order' => 3],
            ['name_uz' => 'Sho\'rvalar',         'name_ru' => 'Супы',             'sort_order' => 4],
            ['name_uz' => 'Asosiy taomlar',      'name_ru' => 'Основные блюда',   'sort_order' => 5],
            ['name_uz' => 'Grill va kaboblar',   'name_ru' => 'Гриль и кебабы',  'sort_order' => 6],
            ['name_uz' => 'Dessertlar',          'name_ru' => 'Десерты',          'sort_order' => 7],
            ['name_uz' => 'Fastfood',            'name_ru' => 'Фастфуд',          'sort_order' => 8],
        ];

        $createdCategories = [];
        foreach ($categories as $catData) {
            $createdCategories[] = Category::create([
                ...$catData,
                'restaurant_id' => $restaurant->id,
                'is_active'     => true,
            ]);
        }

        // Mahsulotlar
        $products = [
            // Sovuq ichimliklar
            ['category' => 0, 'name_uz' => 'Coca-Cola 0.5L', 'name_ru' => 'Кока-Кола 0.5L', 'price' => 12000, 'weight' => 500, 'weight_unit' => 'ml', 'cooking_time_min' => 1],
            ['category' => 0, 'name_uz' => 'Limonad (tabiiy)', 'name_ru' => 'Лимонад (натуральный)', 'price' => 18000, 'weight' => 500, 'weight_unit' => 'ml', 'cooking_time_min' => 5],
            ['category' => 0, 'name_uz' => 'Sharbat (chaqaliq)', 'name_ru' => 'Сок (свежевыжатый)', 'price' => 22000, 'weight' => 400, 'weight_unit' => 'ml', 'cooking_time_min' => 5],
            // Issiq ichimliklar
            ['category' => 1, 'name_uz' => 'Qora choy', 'name_ru' => 'Чёрный чай', 'price' => 8000, 'weight' => 300, 'weight_unit' => 'ml', 'cooking_time_min' => 5, 'is_popular' => true],
            ['category' => 1, 'name_uz' => 'Ko\'k choy', 'name_ru' => 'Зелёный чай', 'price' => 8000, 'weight' => 300, 'weight_unit' => 'ml', 'cooking_time_min' => 5],
            ['category' => 1, 'name_uz' => 'Kapuchino', 'name_ru' => 'Капучино', 'price' => 25000, 'weight' => 300, 'weight_unit' => 'ml', 'cooking_time_min' => 5],
            // Salatlar
            ['category' => 2, 'name_uz' => 'Toshkent salati', 'name_ru' => 'Ташкентский салат', 'price' => 35000, 'weight' => 250, 'weight_unit' => 'g', 'cooking_time_min' => 10, 'calories' => 280],
            ['category' => 2, 'name_uz' => 'Cezar salati', 'name_ru' => 'Салат Цезарь', 'price' => 45000, 'weight' => 300, 'weight_unit' => 'g', 'cooking_time_min' => 10, 'calories' => 350, 'is_popular' => true],
            // Sho'rvalar
            ['category' => 3, 'name_uz' => 'Mastava', 'name_ru' => 'Мастава', 'price' => 38000, 'weight' => 400, 'weight_unit' => 'g', 'cooking_time_min' => 15, 'calories' => 320, 'is_popular' => true],
            ['category' => 3, 'name_uz' => 'Lagʼmon', 'name_ru' => 'Лагман', 'price' => 42000, 'weight' => 450, 'weight_unit' => 'g', 'cooking_time_min' => 20, 'calories' => 450],
            // Asosiy taomlar
            ['category' => 4, 'name_uz' => 'O\'zbek oshi (palov)', 'name_ru' => 'Плов по-узбекски', 'price' => 55000, 'weight' => 400, 'weight_unit' => 'g', 'cooking_time_min' => 20, 'calories' => 600, 'is_popular' => true],
            ['category' => 4, 'name_uz' => 'Manti', 'name_ru' => 'Манты', 'price' => 48000, 'weight' => 350, 'weight_unit' => 'g', 'cooking_time_min' => 30, 'calories' => 520],
            ['category' => 4, 'name_uz' => 'Xoʼrak (Dimlamalı)', 'name_ru' => 'Дымлама', 'price' => 65000, 'weight' => 450, 'weight_unit' => 'g', 'cooking_time_min' => 25, 'calories' => 580],
            // Grill
            ['category' => 5, 'name_uz' => 'Kabob (qo\'y go\'shti)', 'name_ru' => 'Шашлык (баранина)', 'price' => 75000, 'weight' => 300, 'weight_unit' => 'g', 'cooking_time_min' => 20, 'calories' => 480, 'is_popular' => true],
            ['category' => 5, 'name_uz' => 'Tovuq grili', 'name_ru' => 'Гриль курица', 'price' => 65000, 'weight' => 350, 'weight_unit' => 'g', 'cooking_time_min' => 25, 'calories' => 420],
            // Dessertlar
            ['category' => 6, 'name_uz' => 'Tiramisu', 'name_ru' => 'Тирамису', 'price' => 40000, 'weight' => 150, 'weight_unit' => 'g', 'cooking_time_min' => 5, 'calories' => 380],
            ['category' => 6, 'name_uz' => 'Qaymoq', 'name_ru' => 'Сметана', 'price' => 18000, 'weight' => 200, 'weight_unit' => 'g', 'cooking_time_min' => 2],
            // Fastfood
            ['category' => 7, 'name_uz' => 'Burger (mol go\'shti)', 'name_ru' => 'Бургер (говядина)', 'price' => 55000, 'weight' => 350, 'weight_unit' => 'g', 'cooking_time_min' => 15, 'is_popular' => true],
            ['category' => 7, 'name_uz' => 'Kartoshka fri', 'name_ru' => 'Картошка фри', 'price' => 22000, 'weight' => 200, 'weight_unit' => 'g', 'cooking_time_min' => 10],
        ];

        foreach ($products as $index => $prodData) {
            $catIndex = $prodData['category'];
            unset($prodData['category']);

            $product = Product::create([
                ...$prodData,
                'restaurant_id' => $restaurant->id,
                'category_id'   => $createdCategories[$catIndex]->id,
                'is_active'     => true,
                'is_available'  => true,
                'description_uz' => 'O\'zbek oshxonasining an\'anaviy mazali taomi',
                'description_ru' => 'Традиционное блюдо узбекской кухни',
            ]);
        }

        // Stollar (20 ta)
        for ($i = 1; $i <= 20; $i++) {
            $floor = $i <= 10 ? 1 : 2;
            Table::create([
                'restaurant_id' => $restaurant->id,
                'number'        => $i,
                'name'          => "Stol {$i}",
                'capacity'      => $i % 3 === 0 ? 6 : ($i % 2 === 0 ? 4 : 2),
                'status'        => TableStatus::AVAILABLE,
                'floor'         => $floor,
                'qr_code'       => Str::uuid(),
                'x_position'    => ($i % 5) * 120 + 20,
                'y_position'    => (int)(($i - 1) / 5) * 120 + 20,
                'is_active'     => true,
            ]);
        }

        $this->command->info('✅ ZimZim POS demo ma\'lumotlari yaratildi!');
        $this->command->table(
            ['Rol', 'Telefon', 'Parol'],
            [
                ['Super Admin', '+998901234567', 'Admin123!'],
                ['Admin',       '+998901111111', 'Admin123!'],
                ['Ofitsiant',   '+998902222222', 'pass123'],
                ['Oshpaz',      '+998903333333', 'pass123'],
                ['Kuryer',      '+998904444444', 'pass123'],
                ['Mijoz',       '+998905555555', 'pass123'],
            ]
        );
    }
}
