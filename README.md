# 🍽️ ZimZim POS — Restoran Avtomatlashtirish Tizimi

O'zbekistondagi kafe va restoranlar uchun to'liq avtomatlashtirish tizimi. **Zimzim** dasturining to'liq clone loyihasi.

---

## 📦 Loyiha Tarkibi

```
zimzimpos/
├── backend/          → Laravel 12 REST API
├── desktop_app/      → Flutter Desktop (Admin Panel)
├── customer_app/     → Flutter Mobile (Mijozlar ilovasi)
└── worker_app/       → Flutter Mobile (Xodimlar ilovasi)
```

---

## 🏗️ Texnologiyalar

| Qism | Texnologiya |
|------|-------------|
| **Backend** | Laravel 12, PHP 8.2+, MySQL |
| **Auth** | JWT (tymon/jwt-auth) |
| **Real-time** | Pusher / Laravel Broadcasting |
| **Desktop** | Flutter + fluent_ui (Windows/macOS/Linux) |
| **Mobile** | Flutter (Android/iOS) |
| **State** | Provider (Flutter) |
| **Charts** | fl_chart |

---

## 👥 Foydalanuvchi Rollari

| Rol | Ilova | Imkoniyatlar |
|-----|-------|-------------|
| `super_admin` | Desktop | Barcha restoranlarni boshqarish |
| `admin` | Desktop | O'z restorannini boshqarish |
| `waiter` | Worker App | Stol boshqaruvi, zakaz yaratish, to'lov |
| `chef` | Worker App | Kitchen Display System (KDS) |
| `courier` | Worker App | Yetkazib berish kuzatuvi |
| `customer` | Customer App | Zakaz berish, kuzatish, izoh |

---

## 🚀 O'rnatish

### 1. Backend (Laravel 12)

```bash
cd backend

# .env sozlash
cp .env.example .env

# .env ichida to'ldirish kerak:
# DB_DATABASE=zimzim_pos
# DB_USERNAME=root
# DB_PASSWORD=yourpassword

# Composer o'rnatish (PHP 8.2+ kerak)
composer install

# App key
php artisan key:generate

# JWT secret
php artisan jwt:secret

# Ma'lumotlar bazasini sozlash
php artisan migrate --seed

# Storage link
php artisan storage:link

# Serverni ishga tushirish
php artisan serve --port=8000
```

#### Seeder tomonidan yaratilgan demo hisoblar:

| Rol | Telefon | Parol |
|-----|---------|-------|
| Super Admin | +998901234567 | Admin123! |
| Admin | +998901111111 | Admin123! |
| Ofitsiant | +998902222222 | pass123 |
| Oshpaz | +998903333333 | pass123 |
| Kuryer | +998904444444 | pass123 |
| Mijoz | +998905555555 | pass123 |

---

### 2. Desktop Admin Panel

```bash
cd desktop_app

# Flutter 3.19+ kerak
flutter pub get

# Windows uchun
flutter run -d windows

# macOS uchun
flutter run -d macos

# Linux uchun
flutter run -d linux
```

---

### 3. Customer App (Mijozlar)

```bash
cd customer_app
flutter pub get

# Android
flutter run -d android

# iOS
flutter run -d ios
```

---

### 4. Worker App (Xodimlar)

```bash
cd worker_app
flutter pub get
flutter run -d android
```

---

## 🌐 API Endpointlar

### Authentication
```
POST /api/auth/register    → Ro'yxatdan o'tish
POST /api/auth/login       → Kirish
POST /api/auth/logout      → Chiqish
POST /api/auth/refresh     → Token yangilash
GET  /api/auth/me          → Joriy foydalanuvchi
```

### Public (Autentifikatsiyasiz)
```
GET /api/public/restaurants              → Barcha restoranlar
GET /api/public/restaurants/{id}         → Restoran menyusi
GET /api/public/tables/{qrCode}/menu     → QR kod orqali menyu
GET /api/public/search                   → Qidiruv
```

### Admin
```
GET/POST   /api/admin/restaurants        → Restoranlar CRUD
GET/POST   /api/admin/categories         → Kategoriyalar CRUD
GET/POST   /api/admin/products           → Mahsulotlar CRUD
GET/POST   /api/admin/tables             → Stollar CRUD
GET        /api/admin/orders/live        → Faol zakazlar
PATCH      /api/admin/orders/{id}/status → Holat yangilash
GET/POST   /api/admin/staff              → Xodimlar CRUD
GET        /api/admin/reports/daily      → Kunlik hisobot
GET        /api/admin/reports/monthly    → Oylik hisobot
```

### Customer
```
POST /api/customer/orders              → Zakaz berish
GET  /api/customer/orders              → Mening zakazlarim
GET  /api/customer/orders/{id}/track   → Kuzatish
POST /api/customer/orders/{id}/review  → Izoh
```

### Waiter (Ofitsiant)
```
GET  /api/waiter/orders                → Zakazlar
POST /api/waiter/orders                → Stol uchun zakaz
POST /api/waiter/orders/{id}/checkout  → To'lov
GET  /api/waiter/tables                → Stollar
```

### Kitchen (Oshpaz)
```
GET  /api/kitchen/queue                          → Navbat
POST /api/kitchen/orders/{id}/start-cooking      → Boshlash
POST /api/kitchen/orders/{id}/mark-ready         → Tayyor
POST /api/kitchen/items/{id}/ready               → Mahsulot tayyor
```

### Courier (Kuryer)
```
GET   /api/courier/deliveries                    → Yetkazishlar
PATCH /api/courier/orders/{id}/picked-up         → Olib ketildi
PATCH /api/courier/orders/{id}/delivered         → Yetkazildi
```

---

## 📡 Real-time WebSocket Kanallar

```
Private: restaurant.{restaurantId}  → Admin, Ofitsiant
Private: kitchen.{restaurantId}     → Oshpaz
Private: user.{userId}              → Mijoz
Private: courier.{courierId}        → Kuryer
```

**Eventlar:**
- `new.order`             → Yangi zakaz keldi
- `order.status.changed`  → Zakaz holati o'zgardi

---

## 🎨 Desktop App Ekranlari

| Ekran | Tavsif |
|-------|--------|
| **Login** | Professional login sahifasi |
| **Dashboard** | Real-time statistika, haftalik grafik, live zakazlar |
| **Zakazlar** | Kanban board (Pending → Ready), detail panel |
| **Stollar** | Floor plan grid, status boshqaruvi |
| **Menyu** | Kategoriya + mahsulotlar CRUD |
| **Xodimlar** | Staff boshqaruvi, rol filter |
| **Hisobotlar** | Kunlik/oylik hisobot, grafiklar |
| **Sozlamalar** | Profil, printer, restoran sozlamalari |

---

## 📱 Customer App Ekranlari

| Ekran | Tavsif |
|-------|--------|
| **Splash** | Animatsiyali kirish |
| **Login/Register** | Telefon + parol |
| **Home** | Promo bannerlar, restoranlar ro'yxati |
| **Restoran Menyusi** | Kategoriya tabs, mahsulot grid |
| **Mahsulot Detail** | Modifikatorlar, miqdor, izoh |
| **Savat** | Zakaz turi, to'lov usuli, jami |
| **Zakaz Kuzatuvi** | Real-time progress stepper |
| **Mening Zakazlarim** | Faol va tarix |
| **Profil** | Hisob ma'lumotlari |

---

## 📱 Worker App Ekranlari

### Ofitsiant
| Ekran | Tavsif |
|-------|--------|
| **Stollar** | Color-coded grid (bo'sh/band/bron) |
| **Zakaz Yaratish** | Kategoriya + mahsulot + savat |
| **Stol Zakazi** | Zakaz detali + checkout |
| **Zakazlar** | Barcha faol zakazlar |

### Oshpaz (KDS)
| Ekran | Tavsif |
|-------|--------|
| **Kitchen Queue** | Pulse animatsiya (yangi), vaqt hisobi |
| **Mahsulot Ready** | Birma-bir tayyor belgilash |
| **Zakaz Ready** | Barcha tayyor → Ofitsiant xabardor |

### Kuryer
| Ekran | Tavsif |
|-------|--------|
| **Yetkazishlar** | Aktiv yetkazishlar |
| **Olib ketish** | Statusni yangilash |
| **Yetkazildi** | Tugallash + Mijozga qo'ng'iroq |

---

## 🗄️ Ma'lumotlar Bazasi Sxemasi

```
restaurants         → Restoranlar
users               → Foydalanuvchilar (barcha rollar)
categories          → Menyu kategoriyalari
products            → Mahsulotlar
modifier_groups     → Modifikator guruhlari
modifiers           → Modifikatorlar (o'lcham, qo'shimcha)
tables              → Stollar (QR kod bilan)
orders              → Zakazlar
order_items         → Zakaz mahsulotlari
order_item_modifiers→ Tanlangan modifikatorlar
order_status_logs   → Holat tarixi
payments            → To'lovlar
shifts              → Smenalar
reviews             → Mijoz izohlari
reservations        → Bron qilishlar
customer_addresses  → Yetkazish manzillari
printer_settings    → Printer sozlamalari
notifications       → Bildirishnomalar
```

---

## 📄 Litsenziya

MIT License — Erkin foydalaning va o'zgartiring.

---

> **ZimZim POS** — O'zbekiston kafe va restoranlari uchun zamonaviy avtomatlashtirish tizimi 🇺🇿
