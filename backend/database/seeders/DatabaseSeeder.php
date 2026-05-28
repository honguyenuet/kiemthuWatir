<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        User::create([
            'username' => 'Admin',
            'email' => 'admin@gmail.com',
            'password' => bcrypt('Admin12345'),
            'role' => 'admin',
            'phone' => '0912345678',
            'address' => 'Hà Nội',
            'address_card' => '012345678901',
            'status' => 'active',
            'email_verified_at' => now(),
        ]);

        User::create([
            'username' => 'Manager',
            'email' => 'manager@gmail.com',
            'password' => bcrypt('Manager12345'),
            'role' => 'manager',
            'phone' => '0923456789',
            'address' => 'Hà Nội',
            'address_card' => '012345678902',
            'status' => 'active',
            'email_verified_at' => now(),
        ]);

        User::create([
            'username' => 'User',
            'email' => '1@gmail.com',
            'password' => bcrypt('Bao12345'),
            'role' => 'user',
            'phone' => '0934567890',
            'address' => 'Hà Nội',
            'address_card' => '012345678903',
            'status' => 'active',
            'email_verified_at' => now(),
        ]);
    }
}
