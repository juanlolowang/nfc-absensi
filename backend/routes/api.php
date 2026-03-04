<?php

use App\Http\Controllers\Api\AdminController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DosenController;
use App\Http\Controllers\Api\MahasiswaController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes — Sistem Absensi NFC
|--------------------------------------------------------------------------
*/

// ─── Auth (public) ──────────────────────────────────────────────────────────
Route::prefix('v1/auth')->group(function () {
    Route::post('login', [AuthController::class, 'login']);
});

// ─── Authenticated routes ────────────────────────────────────────────────────
Route::prefix('v1')->middleware(['auth:sanctum'])->group(function () {

    // Profil & Logout (semua role)
    Route::get('auth/me', [AuthController::class, 'me']);
    Route::post('auth/logout', [AuthController::class, 'logout']);

    // ─── Mahasiswa ──────────────────────────────────────────────────────────
    Route::prefix('mahasiswa')
        ->middleware('role:mahasiswa')
        ->group(function () {
            Route::get('jadwal', [MahasiswaController::class, 'jadwal']);
            Route::post('absen', [MahasiswaController::class, 'absen']);
            Route::get('riwayat', [MahasiswaController::class, 'riwayat']);
        });

    // ─── Dosen ──────────────────────────────────────────────────────────────
    Route::prefix('dosen')
        ->middleware('role:dosen')
        ->group(function () {
            Route::get('mata-kuliah', [DosenController::class, 'mataKuliah']);
            Route::get('absensi/{jadwal_id}', [DosenController::class, 'absensiJadwal']);
            Route::get('laporan/{mk_id}', [DosenController::class, 'laporan']);
        });

    // ─── Admin ──────────────────────────────────────────────────────────────
    Route::prefix('admin')
        ->middleware('role:admin')
        ->group(function () {
            Route::get('dashboard', [AdminController::class, 'dashboard']);

            // Mahasiswa
            Route::get('mahasiswas', [AdminController::class, 'indexMahasiswa']);
            Route::post('mahasiswas', [AdminController::class, 'storeMahasiswa']);
            Route::delete('mahasiswas/{id}', [AdminController::class, 'destroyMahasiswa']);

            // NFC Tags
            Route::get('nfc-tags', [AdminController::class, 'indexNfcTag']);
            Route::post('nfc-tags', [AdminController::class, 'storeNfcTag']);
            Route::delete('nfc-tags/{id}', [AdminController::class, 'destroyNfcTag']);

            // Jadwal
            Route::get('jadwals', [AdminController::class, 'indexJadwal']);
            Route::post('jadwals', [AdminController::class, 'storeJadwal']);
        });
});
