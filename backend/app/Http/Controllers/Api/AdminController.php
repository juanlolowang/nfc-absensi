<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Dosen;
use App\Models\Jadwal;
use App\Models\MataKuliah;
use App\Models\Mahasiswa;
use App\Models\NfcTag;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AdminController extends Controller
{
    // ─── Mahasiswa ──────────────────────────────────────────────────────────────

    public function indexMahasiswa()
    {
        $mahasiswas = Mahasiswa::with('user')->get()->map(fn($m) => [
            'id'      => $m->id,
            'nim'     => $m->nim,
            'nama'    => $m->user->name,
            'email'   => $m->user->email,
            'prodi'   => $m->prodi,
            'angkatan' => $m->angkatan,
        ]);

        return response()->json(['mahasiswas' => $mahasiswas]);
    }

    public function storeMahasiswa(Request $request)
    {
        $data = $request->validate([
            'name'     => 'required|string|max:255',
            'email'    => 'required|email|unique:users,email',
            'password' => 'required|min:6',
            'nim'      => 'required|unique:mahasiswas,nim',
            'prodi'    => 'required|string',
            'angkatan' => 'required|digits:4',
        ]);

        $user = User::create([
            'name'     => $data['name'],
            'email'    => $data['email'],
            'password' => Hash::make($data['password']),
            'role'     => 'mahasiswa',
        ]);

        $mahasiswa = Mahasiswa::create([
            'user_id'  => $user->id,
            'nim'      => $data['nim'],
            'prodi'    => $data['prodi'],
            'angkatan' => $data['angkatan'],
        ]);

        return response()->json(['message' => 'Mahasiswa berhasil ditambahkan.', 'mahasiswa' => $mahasiswa], 201);
    }

    public function destroyMahasiswa($id)
    {
        $mahasiswa = Mahasiswa::findOrFail($id);
        $mahasiswa->user->delete(); // cascade ke mahasiswa & tokens

        return response()->json(['message' => 'Mahasiswa berhasil dihapus.']);
    }

    // ─── NFC Tags ────────────────────────────────────────────────────────────────

    public function indexNfcTag()
    {
        $tags = NfcTag::with('jadwal.mataKuliah')->get()->map(fn($t) => [
            'id'          => $t->id,
            'uid'         => $t->uid,
            'label'       => $t->label,
            'aktif'       => $t->aktif,
            'jadwal_id'   => $t->jadwal_id,
            'mata_kuliah' => $t->jadwal->mataKuliah->nama,
            'ruangan'     => $t->jadwal->ruangan,
        ]);

        return response()->json(['nfc_tags' => $tags]);
    }

    public function storeNfcTag(Request $request)
    {
        $data = $request->validate([
            'uid'       => 'required|string|unique:nfc_tags,uid',
            'jadwal_id' => 'required|exists:jadwals,id',
            'label'     => 'nullable|string|max:100',
        ]);

        $tag = NfcTag::create($data);

        return response()->json(['message' => 'NFC tag berhasil didaftarkan.', 'tag' => $tag], 201);
    }

    public function destroyNfcTag($id)
    {
        NfcTag::findOrFail($id)->delete();

        return response()->json(['message' => 'NFC tag berhasil dihapus.']);
    }

    // ─── Jadwal ──────────────────────────────────────────────────────────────────

    public function indexJadwal()
    {
        $jadwals = Jadwal::with('mataKuliah.dosen.user')->get()->map(fn($j) => [
            'id'          => $j->id,
            'mata_kuliah' => $j->mataKuliah->nama,
            'dosen'       => $j->mataKuliah->dosen->user->name,
            'hari'        => $j->hari,
            'jam_mulai'   => $j->jam_mulai,
            'jam_selesai' => $j->jam_selesai,
            'ruangan'     => $j->ruangan,
            'aktif'       => $j->aktif,
        ]);

        return response()->json(['jadwals' => $jadwals]);
    }

    public function storeJadwal(Request $request)
    {
        $data = $request->validate([
            'mata_kuliah_id'  => 'required|exists:mata_kuliahs,id',
            'hari'            => 'required|in:Senin,Selasa,Rabu,Kamis,Jumat,Sabtu',
            'jam_mulai'       => 'required|date_format:H:i',
            'jam_selesai'     => 'required|date_format:H:i|after:jam_mulai',
            'ruangan'         => 'required|string',
            'toleransi_menit' => 'nullable|integer|min:0|max:60',
        ]);

        $jadwal = Jadwal::create($data);

        return response()->json(['message' => 'Jadwal berhasil ditambahkan.', 'jadwal' => $jadwal], 201);
    }

    // ─── Statistik Dashboard ──────────────────────────────────────────────────────

    public function dashboard()
    {
        return response()->json([
            'total_mahasiswa'   => Mahasiswa::count(),
            'total_dosen'       => Dosen::count(),
            'total_mata_kuliah' => MataKuliah::count(),
            'absensi_hari_ini'  => \App\Models\Absensi::whereDate('waktu_scan', today())->count(),
        ]);
    }
}
