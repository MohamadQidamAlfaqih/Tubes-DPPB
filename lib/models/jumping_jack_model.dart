class JumpingJackModel {
  final int id;
  final String namaSesi;
  final int repetisi;
  final int jumlahSet;
  final int durasiDetik;
  final int kalori;
  final String tanggal;
  final String catatan;

  JumpingJackModel({
    required this.id,
    required this.namaSesi,
    required this.repetisi,
    required this.jumlahSet,
    required this.durasiDetik,
    required this.kalori,
    required this.tanggal,
    this.catatan = '',
  });

  factory JumpingJackModel.fromJson(Map<String, dynamic> json) {
    return JumpingJackModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      namaSesi: json['nama_sesi']?.toString() ?? '',
      repetisi: int.tryParse(json['repetisi']?.toString() ?? '') ?? 0,
      jumlahSet: int.tryParse(json['jumlah_set']?.toString() ?? '') ?? 1,
      durasiDetik: int.tryParse(json['durasi_detik']?.toString() ?? '') ?? 0,
      kalori: int.tryParse(json['kalori']?.toString() ?? '') ?? 0,
      tanggal: json['tanggal']?.toString() ?? '',
      catatan: json['catatan']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_sesi': namaSesi,
      'repetisi': repetisi,
      'jumlah_set': jumlahSet,
      'durasi_detik': durasiDetik,
      'kalori': kalori,
      'tanggal': tanggal,
      'catatan': catatan,
    };
  }
}