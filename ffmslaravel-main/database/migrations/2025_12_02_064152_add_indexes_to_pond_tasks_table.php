<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pond_tasks', function (Blueprint $table) {
            $table->id();

            $table->foreignId('pond_id')->constrained('ponds')->onDelete('cascade');
            $table->foreignId('task_id')->constrained('tasks')->onDelete('cascade');

      
            $table->foreignId('user_id')->nullable()->constrained('users')->onDelete('cascade');
            $table->enum('status', ['pending', 'completed', 'canceled'])->default('pending');

          
            $table->date('date');

        
            $table->timestamps();
            $table->softDeletes();

            $table->index('pond_id');
            $table->index('task_id');
            $table->index('date');
            $table->index('status');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pond_tasks');
    }
};
