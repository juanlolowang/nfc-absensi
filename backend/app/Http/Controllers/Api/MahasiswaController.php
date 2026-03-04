<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Absensi;
use App\Models\Jadwal;
use App\Models\NfcTag;
use Carbon\Carbon;
use Illuminate\Http\Request;

class MahasiswaController extends Controller
{
    /**
     * Ambil jadwal kuliah mahasiswa hari ini.
     */
    public function jadwal(Request $request)
    {
        $hariIni = Carbon::now()->locale('id')->isoFormat('dddd'); // Senin, Selasa, dst
        $mahasiswa = $request->user()->mahasiswa;

        if (! $mahasiswa) {
            return response()->json(['message' => 'Profil mahasiswa tidak ditemukan.'], 404);
        }

        // Ambil semua jadwal aktif untuk hari ini
        $jadwals = Jadwal::with(['mataKuliah.dosen.user'])
            ->where('hari', $hariIni)
            ->where('aktif', true)
            ->get()
            ->map(function ($jadwal) use ($mahasiswa) {
                // Cek apakah sudah absen
                $absensi = Absensi::where('mahasiswa_id', $mahasiswa->id)
                    ->where('jadwal_id', $jadwal->id)
                    ->whereDate('waktu_scan', today())
                    ->first();

                return [
                    'id'          => $jadwal->id,
                    'mata_kuliah' => $jadwal->mataKuliah->nama,
                    'kode'        => $jadwal->mataKuliah->kode,
                    'dosen'       => $jadwal->mataKuliah->dosen->user->name,
                    'ruangan'     => $jadwal->ruangan,
                    'jam_mulai'   => $jadwal->jam_mulai,
                    'jam_selesai' => $jadwal->jam_selesai,
                    'sudah_absen' => (bool) $absensi,
                    'status'      => $absensi?->status,
                ];
            });

        return response()->json(['jadwals' => $jadwals]);
    }

    /**
     * Submit absensi via NFC UID.
     */
    public function absen(Request $request)
    {
        $request->validate([
            'nfc_uid'   => 'required|string',
            'latitude'  => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
        ]);

        $mahasiswa = $request->user()->mahasiswa;
        if (! $mahasiswa) {
            return response()->json(['message' => 'Profil mahasiswa tidak ditemukan.'], 404);
        }

        // Cari NFC tag
        $nfcTag = NfcTag::where('uid', $request->nfc_uid)
            ->where('aktif', true)
            ->with('jadwal.mataKuliah')
            ->first();

        if (! $nfcTag) {
            return response()->json(['message' => 'NFC tag tidak dikenal atau tidak aktif.'], 422);
        }

        $jadwal = $nfcTag->jadwal;
        $now    = Carbon::now();

        // Validasi hari
        $hariIni = $now->locale('id')->isoFormat('dddd');
        if ($jadwal->hari !== $hariIni) {
            return response()->json([
                'message' => "NFC tag ini untuk hari {$jadwal->hari}, hari ini {$hariIni}.",
            ], 422);
        }

        // Validasi waktu (dalam rentang jam kuliah)
        $jamMulai   = Carbon::parse($jadwal->jam_mulai);
        $jamSelesai = Carbon::parse($jadwal->jam_selesai);
        $batasTerlambat = $jamMulai->copy()->addMinutes($jadwal->toleransi_menit);

        if ($now->lt($jamMulai)) {
            return response()->json(['message' => 'Kelas belum dimulai.'], 422);
        }

        if ($now->gt($jamSelesai)) {
            return response()->json(['message' => 'Waktu absensi sudah habis.'], 422);
        }

        // Cek duplikasi absensi hari ini
        $existing = Absensi::where('mahasiswa_id', $mahasiswa->id)
            ->where('jadwal_id', $jadwal->id)
            ->whereDate('waktu_scan', today())
            ->first();

        if ($existing) {
            return response()->json(['message' => 'Anda sudah melakukan absensi untuk kelas ini.'], 422);
        }

        // Tentukan status
        $status = $now->lte($batasTerlambat) ? 'hadir' : 'terlambat';

        $absensi = Absensi::create([
            'mahasiswa_id' => $mahasiswa->id,
            'jadwal_id'    => $jadwal->id,
            'waktu_scan'   => $now,
            'status'       => $status,
            'latitude'     => $request->latitude,
            'longitude'    => $request->longitude,
            'nfc_uid'      => $request->nfc_uid,
        ]);

        return response()->json([
            'message'     => 'Absensi berhasil!',
            'status'      => $status,
            'mata_kuliah' => $jadwal->mataKuliah->nama,
            'waktu'       => $now->format('H:i:s'),
        ]);
    }

    /**
     * Riwayat absensi mahasiswa.
     */
    public function riwayat(Request $request)
    {
        $mahasiswa = $request->user()->mahasiswa;
        if (! $mahasiswa) {
            return response()->json(['message' => 'Profil mahasiswa tidak ditemukan.'], 404);
        }

        $absensis = Absensi::with(['jadwal.mataKuliah'])
            ->where('mahasiswa_id', $mahasiswa->id)
            ->orderByDesc('waktu_scan')
            ->paginate(20);

        $data = $absensis->map(function ($absensi) {
            return [
                'id'          => $absensi->id,
                'mata_kuliah' => $absensi->jadwal->mataKuliah->nama,
                'kode'        => $absensi->jadwal->mataKuliah->kode,
                'tanggal'     => Carbon::parse($absensi->waktu_scan)->format('d M Y'),
                'waktu'       => Carbon::parse($absensi->waktu_scan)->format('H:i'),
                'status'      => $absensi->status,
            ];
        });

        return response()->json([
            'riwayat'     => $data,
            'total'       => $absensis->total(),
            'current_page' => $absensis->currentPage(),
            'last_page'   => $absensis->lastPage(),
        ]);
    }
}
