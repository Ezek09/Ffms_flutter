<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('transfer_logs', function (Blueprint $table) {
            // Drop the foreign key constraint first
            $table->dropForeign(['to_net_id']);

            // Make column nullable
            $table->unsignedBigInteger('to_net_id')->nullable()->change();

            // Re-add the foreign key
            $table->foreign('to_net_id')->references('id')->on('nets')->onDelete('cascade');
        });
    }

    public function down(): void
    {
        Schema::table('transfer_logs', function (Blueprint $table) {
            $table->dropForeign(['to_net_id']);
            $table->unsignedBigInteger('to_net_id')->nullable(false)->change();
            $table->foreign('to_net_id')->references('id')->on('nets')->onDelete('cascade');
        });
    }
};
