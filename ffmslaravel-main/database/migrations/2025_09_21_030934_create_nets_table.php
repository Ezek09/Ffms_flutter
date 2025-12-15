<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
      
        if (!Schema::hasTable('nets')) {
            Schema::create('nets', function (Blueprint $table) {
                $table->id();

                $table->unsignedBigInteger('pond_id');
                $table->foreign('pond_id')->references('id')->on('ponds')->onDelete('cascade');

                $table->string('identifier', 100);
                $table->integer('quantity')->default(0); 
                $table->timestamps();
                $table->softDeletes();

                
                $table->index('pond_id');
                $table->index('identifier');
            });
        }
    }

    public function down(): void
    {
        
        if (Schema::hasTable('nets')) {
            Schema::dropIfExists('nets');
        }
    }
};
