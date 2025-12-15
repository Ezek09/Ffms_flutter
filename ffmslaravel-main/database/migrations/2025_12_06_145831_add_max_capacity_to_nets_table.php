<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('nets', function (Blueprint $table) {
            $table->integer('max_capacity')->nullable()->after('quantity')
                  ->comment('Maximum fish capacity for this net');
        });
    }

    public function down(): void
    {
        Schema::table('nets', function (Blueprint $table) {
            $table->dropColumn('max_capacity');
        });
    }
};
