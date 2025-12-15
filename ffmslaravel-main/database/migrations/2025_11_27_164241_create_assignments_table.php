<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
   
    public function up(): void
    {
        Schema::create('assignments', function (Blueprint $table) {
            $table->id();

      
            $table->unsignedBigInteger('user_id');  
            $table->unsignedBigInteger('pond_id')->nullable();
            $table->unsignedBigInteger('net_id')->nullable();

   
            $table->timestamps();

          
            $table->foreign('user_id')
                ->references('id')->on('users')
                ->onDelete('cascade');

            $table->foreign('pond_id')
                ->references('id')->on('ponds')
                ->onDelete('cascade');

            $table->foreign('net_id')
                ->references('id')->on('nets')
                ->onDelete('cascade');

           
            $table->index('user_id');  
            $table->index('pond_id');   
            $table->index('net_id');    
      
            $table->index('created_at'); 
            $table->softDeletes();
        });
    }

  
    public function down(): void
    {
        Schema::dropIfExists('assignments');
    }
};
