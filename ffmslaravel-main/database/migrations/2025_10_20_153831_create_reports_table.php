<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('reports', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('pond_id');    
            $table->unsignedBigInteger('worker_id');  
            $table->text('reason');
            $table->string('image')->nullable();
            $table->enum('status', ['Pending', 'Reviewed', 'Resolved'])->default('Pending');
            $table->timestamps();

       
            $table->foreign('pond_id')->references('id')->on('ponds')->onDelete('cascade');
            $table->foreign('worker_id')->references('id')->on('users')->onDelete('cascade');

       
            $table->index('pond_id');
            $table->index('worker_id');
            $table->index('status');
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reports');
    }
};
