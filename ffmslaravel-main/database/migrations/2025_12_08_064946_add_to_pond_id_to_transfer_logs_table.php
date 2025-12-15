<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{

   public function up()
{
    Schema::table('transfer_logs', function (Blueprint $table) {
        $table->unsignedBigInteger('to_pond_id')->nullable()->after('from_net_id');

        // Optional: add foreign key if you have ponds table
        $table->foreign('to_pond_id')->references('id')->on('ponds')->onDelete('set null');
    });
}

public function down()
{
    Schema::table('transfer_logs', function (Blueprint $table) {
        $table->dropForeign(['to_pond_id']);
        $table->dropColumn('to_pond_id');
    });
}

};
