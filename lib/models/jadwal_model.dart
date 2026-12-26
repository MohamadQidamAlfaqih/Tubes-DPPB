class JadwalModel {
  final int id;
  final String namaLatihan;
  final String tanggal;
  final String waktuMulai;
  final int durasiMenit;
  final String catatan;

  JadwalModel({
    required this.id,
    required this.namaLatihan,
    required this.tanggal,
    required this.waktuMulai,
    required this.durasiMenit,
    this.catatan = '',
  });

  factory JadwalModel.fromJson(Map<String, dynamic> json) {
    return JadwalModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      namaLatihan: json['nama_latihan']?.toString() ?? '',
      tanggal: json['tanggal']?.toString() ?? '',
      waktuMulai: json['waktu_mulai']?.toString() ?? '',
      durasiMenit: int.tryParse(json['durasi_menit']?.toString() ?? '') ?? 0,
      catatan: json['catatan']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_latihan': namaLatihan,
      'tanggal': tanggal,
      'waktu_mulai': waktuMulai,
      'durasi_menit': durasiMenit,
      'catatan': catatan,
    };
  }
}