<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('tables', function (Blueprint $table) {
            $table->id();
            $table->foreignId('restaurant_id')->constrained()->cascadeOnDelete();
            $table->integer('number');
            $table->string('name')->nullable();
            $table->integer('capacity')->default(4);
            $table->string('status')->default('available');
            $table->integer('floor')->default(1);
            $table->string('section')->nullable();
            $table->string('qr_code')->unique();
            $table->float('x_position')->default(0);
            $table->float('y_position')->default(0);
            $table->string('shape')->default('rectangle');
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('tables');
    }
};
