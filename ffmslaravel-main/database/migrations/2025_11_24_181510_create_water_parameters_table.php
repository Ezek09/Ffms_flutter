<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('water_parameters', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pond_id')->constrained('ponds')->onDelete('cascade')->index();
            $table->integer('week');
            $table->integer('month');
            $table->decimal('temperature', 5, 2);
            $table->decimal('ph', 3, 2);
            $table->decimal('do', 5, 2);
            $table->decimal('nitrate', 5, 2)->nullable();
            $table->timestamps();

            $table->unique(['pond_id', 'week', 'month']);
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('water_parameters');
    }
};
