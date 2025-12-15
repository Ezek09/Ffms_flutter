<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
 
    public function up(): void
    {
        Schema::create('breeder_stocking_logs', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id');   
            $table->unsignedBigInteger('pond_id');   
            $table->string('species');               
            $table->integer('male_quantity')->default(0);
            $table->integer('female_quantity')->default(0);
            $table->string('hapa_name')->nullable(); 
            $table->string('action_type');           
            $table->date('action_date');             
            $table->timestamps();


            $table->foreign('user_id')->references('id')->on('users')->onDelete('cascade');
            $table->foreign('pond_id')->references('id')->on('ponds')->onDelete('cascade');

     
            $table->index('user_id');
            $table->index('pond_id');
            $table->index('action_date');
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('breeder_stocking_logs');
    }
};
