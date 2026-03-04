<?php

namespace Database\Seeders;

use App\Models\Dosen;
use App\Models\Jadwal;
use App\Models\Mahasiswa;
use App\Models\MataKuliah;
use App\Models\NfcTag;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // ─── Admin ────────────────────────────────────────────────────────────
        User::create([
            'name'     => 'Admin Sistem',
            'email'    => 'admin@absensi.test',
            'password' => Hash::make('password'),
            'role'     => 'admin',
        ]);

        // ─── Dosen ───────────────────────────────────────────────────────────
        $dosenUser = User::create([
            'name'     => 'Dr. Budi Santoso',
            'email'    => 'dosen@absensi.test',
            'password' => Hash::make('password'),
            'role'     => 'dosen',
        ]);

        $dosen = Dosen::create([
            'user_id' => $dosenUser->id,
            'nip'     => '197001011990011001',
            'prodi'   => 'Teknik Informatika',
        ]);

        // ─── Mata Kuliah ──────────────────────────────────────────────────────
        $mk = MataKuliah::create([
            'kode'     => 'TI301',
            'nama'     => 'Pemrograman Mobile',
            'sks'      => 3,
            'dosen_id' => $dosen->id,
            'semester' => 'Ganjil 2024/2025',
        ]);

        // ─── Jadwal ───────────────────────────────────────────────────────────
        $jadwal = Jadwal::create([
            'mata_kuliah_id'  => $mk->id,
            'hari'            => 'Rabu',
            'jam_mulai'       => '08:00:00',
            'jam_selesai'     => '10:30:00',
            'ruangan'         => 'Lab Komputer A',
            'toleransi_menit' => 15,
        ]);

        // ─── NFC Tag ─────────────────────────────────────────────────────────
        NfcTag::create([
            'uid'      => '04:AB:CD:EF:12:34',
            'jadwal_id' => $jadwal->id,
            'label'    => 'Lab Komputer A - Pintu Masuk',
            'aktif'    => true,
        ]);

        // ─── Mahasiswa ────────────────────────────────────────────────────────
        for ($i = 1; $i <= 5; $i++) {
            $mhsUser = User::create([
                'name'     => "Mahasiswa Demo $i",
                'email'    => "mahasiswa$i@absensi.test",
                'password' => Hash::make('password'),
                'role'     => 'mahasiswa',
            ]);

            Mahasiswa::create([
                'user_id'  => $mhsUser->id,
                'nim'      => "2021010100$i",
                'prodi'    => 'Teknik Informatika',
                'angkatan' => '2021',
            ]);
        }
    }
}
