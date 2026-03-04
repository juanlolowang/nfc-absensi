<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Absensi;
use App\Models\Jadwal;
use App\Models\Mahasiswa;
use Carbon\Carbon;
use Illuminate\Http\Request;

class DosenController extends Controller
{
    /**
     * Daftar mata kuliah dosen yang sedang login.
     */
    public function mataKuliah(Request $request)
    {
        $dosen = $request->user()->dosen;
        if (! $dosen) {
            return response()->json(['message' => 'Profil dosen tidak ditemukan.'], 404);
        }

        $mataKuliahs = $dosen->mataKuliahs()->with('jadwals')->get()->map(function ($mk) {
            return [
                'id'       => $mk->id,
                'kode'     => $mk->kode,
                'nama'     => $mk->nama,
                'sks'      => $mk->sks,
                'semester' => $mk->semester,
                'jadwals'  => $mk->jadwals->map(fn($j) => [
                    'id'          => $j->id,
                    'hari'        => $j->hari,
                    'jam_mulai'   => $j->jam_mulai,
                    'jam_selesai' => $j->jam_selesai,
                    'ruangan'     => $j->ruangan,
                ]),
            ];
        });

        return response()->json(['mata_kuliahs' => $mataKuliahs]);
    }

    /**
     * Rekap absensi untuk satu sesi jadwal (hari tertentu).
     */
    public function absensiJadwal(Request $request, $jadwalId)
    {
        $jadwal = Jadwal::with('mataKuliah.dosen')->findOrFail($jadwalId);

        // Pastikan jadwal ini milik dosen yang login
        $dosen = $request->user()->dosen;
        if ($jadwal->mataKuliah->dosen_id !== $dosen->id) {
            return response()->json(['message' => 'Akses ditolak.'], 403);
        }

        $tanggal = $request->query('tanggal', today()->toDateString());

        // Semua mahasiswa yang memiliki absensi pada sesi ini
        $absensis = Absensi::with(['mahasiswa.user'])
            ->where('jadwal_id', $jadwalId)
            ->whereDate('waktu_scan', $tanggal)
            ->get()
            ->map(fn($a) => [
                'nim'   => $a->mahasiswa->nim,
                'nama'  => $a->mahasiswa->user->name,
                'waktu' => Carbon::parse($a->waktu_scan)->format('H:i:s'),
                'status' => $a->status,
            ]);

        return response()->json([
            'jadwal'   => [
                'mata_kuliah' => $jadwal->mataKuliah->nama,
                'hari'        => $jadwal->hari,
                'jam_mulai'   => $jadwal->jam_mulai,
                'jam_selesai' => $jadwal->jam_selesai,
                'ruangan'     => $jadwal->ruangan,
            ],
            'tanggal'  => $tanggal,
            'absensi'  => $absensis,
            'total'    => $absensis->count(),
        ]);
    }

    /**
     * Laporan rekapitulasi seluruh sesi untuk satu mata kuliah.
     */
    public function laporan(Request $request, $mkId)
    {
        $dosen = $request->user()->dosen;
        $mataKuliah = $dosen->mataKuliahs()->with('jadwals')->findOrFail($mkId);

        $jadwalIds = $mataKuliah->jadwals->pluck('id');

        $mahasiswas = Mahasiswa::with(['user', 'absensis' => function ($q) use ($jadwalIds) {
            $q->whereIn('jadwal_id', $jadwalIds);
        }])->get();

        $laporan = $mahasiswas->map(function ($mhs) {
            $hadir     = $mhs->absensis->where('status', 'hadir')->count();
            $terlambat = $mhs->absensis->where('status', 'terlambat')->count();
            $total     = $mhs->absensis->count();

            return [
                'nim'        => $mhs->nim,
                'nama'       => $mhs->user->name,
                'hadir'      => $hadir,
                'terlambat'  => $terlambat,
                'total_hadir' => $hadir + $terlambat,
            ];
        });

        return response()->json([
            'mata_kuliah' => $mataKuliah->nama,
            'laporan'     => $laporan,
        ]);
    }
}
