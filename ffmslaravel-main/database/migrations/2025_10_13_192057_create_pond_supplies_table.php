<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::create('pond_supplies', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('pond_id');
            $table->unsignedBigInteger('user_id');
            $table->string('item');
            $table->decimal('quantity', 10, 2);
            $table->decimal('unit_price', 10, 2)->nullable(); 
            $table->enum('status', ['pending','approved','rejected'])->default('pending');
            $table->timestamps();

        
            $table->foreign('pond_id')->references('id')->on('ponds')->onDelete('cascade');
            $table->foreign('user_id')->references('id')->on('users')->onDelete('cascade');

         
            $table->index('pond_id');
            $table->index('user_id');
            $table->index('status');
            $table->softDeletes();
        });
    }

    public function down()
    {
        Schema::dropIfExists('pond_supplies');
    }
};
