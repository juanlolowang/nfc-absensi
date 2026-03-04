class UserModel {
  final int id;
  final String name;
  final String email;
  final String role;
  final Map<String, dynamic>? profile;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profile,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
      profile: json['profile'],
    );
  }
}

class JadwalModel {
  final int id;
  final String mataKuliah;
  final String kode;
  final String dosen;
  final String ruangan;
  final String jamMulai;
  final String jamSelesai;
  final bool sudahAbsen;
  final String? status;

  JadwalModel({
    required this.id,
    required this.mataKuliah,
    required this.kode,
    required this.dosen,
    required this.ruangan,
    required this.jamMulai,
    required this.jamSelesai,
    required this.sudahAbsen,
    this.status,
  });

  factory JadwalModel.fromJson(Map<String, dynamic> json) {
    return JadwalModel(
      id: json['id'],
      mataKuliah: json['mata_kuliah'],
      kode: json['kode'],
      dosen: json['dosen'],
      ruangan: json['ruangan'],
      jamMulai: json['jam_mulai'],
      jamSelesai: json['jam_selesai'],
      sudahAbsen: json['sudah_absen'] ?? false,
      status: json['status'],
    );
  }
}

class AbsensiModel {
  final int id;
  final String mataKuliah;
  final String kode;
  final String tanggal;
  final String waktu;
  final String status;

  AbsensiModel({
    required this.id,
    required this.mataKuliah,
    required this.kode,
    required this.tanggal,
    required this.waktu,
    required this.status,
  });

  factory AbsensiModel.fromJson(Map<String, dynamic> json) {
    return AbsensiModel(
      id: json['id'],
      mataKuliah: json['mata_kuliah'],
      kode: json['kode'],
      tanggal: json['tanggal'],
      waktu: json['waktu'],
      status: json['status'],
    );
  }
}
