<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // Call other seeders here
        $this->call([
            AdminSeeder::class,
            // You can add other seeders here, e.g.
            // UserSeeder::class,
            // PondSeeder::class,
        ]);
    }
}
