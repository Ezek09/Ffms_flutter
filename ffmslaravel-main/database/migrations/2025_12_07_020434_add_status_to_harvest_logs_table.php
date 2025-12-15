<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('harvest_logs', function (Blueprint $table) {
            // Add status column with default pending
            $table->enum('status', ['pending', 'approved', 'rejected'])->default('pending')->after('buyer_name');
        });

        // Update existing rows to 'approved' or 'pending' depending on your choice
        DB::table('harvest_logs')->update(['status' => 'approved']); 
        // or 'pending' if you want them all pending
    }

    public function down(): void
    {
        Schema::table('harvest_logs', function (Blueprint $table) {
            $table->dropColumn('status');
        });
    }
};
