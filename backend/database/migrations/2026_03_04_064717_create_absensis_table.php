<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('absensis', function (Blueprint $table) {
            $table->id();
            $table->foreignId('mahasiswa_id')->constrained('mahasiswas')->onDelete('cascade');
            $table->foreignId('jadwal_id')->constrained()->onDelete('cascade');
            $table->timestamp('waktu_scan');
            $table->enum('status', ['hadir', 'terlambat', 'tidak_hadir'])->default('hadir');
            $table->decimal('latitude', 10, 7)->nullable();
            $table->decimal('longitude', 10, 7)->nullable();
            $table->string('nfc_uid')->nullable(); // UID yang digunakan saat absen
            $table->timestamps();

            // Satu mahasiswa hanya bisa absen sekali per jadwal
            $table->unique(['mahasiswa_id', 'jadwal_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('absensis');
    }
};
