<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
  
    public function up(): void
    {
        Schema::create('audit_trails', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id')->nullable(); 
            $table->string('action'); 
            $table->string('table_name'); 
            $table->unsignedBigInteger('record_id')->nullable();
            $table->json('old_values')->nullable(); 
            $table->json('new_values')->nullable(); 
            $table->timestamps();

       
            $table->foreign('user_id')->references('id')->on('users')->onDelete('set null');
            
            $table->index('table_name');
            $table->index('record_id');
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('audit_trails');
    }
};
