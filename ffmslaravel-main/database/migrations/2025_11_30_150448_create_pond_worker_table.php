<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
  
    public function up(): void
    {
        Schema::create('pond_worker', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pond_id')->constrained()->onDelete('cascade');
            $table->foreignId('worker_id')->constrained('users')->onDelete('cascade');
            $table->timestamps();
            $table->softDeletes();
        });
        
    }

   
    public function down(): void
    {
        Schema::dropIfExists('pond_worker');
    }
};
