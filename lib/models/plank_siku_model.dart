class PlankSikuModel {
  final int id;
  final String namaSesi;
  final int durasiDetik;
  final int jumlahSet;
  final String level;
  final String tanggal;
  final String catatan;

  PlankSikuModel({
    required this.id,
    required this.namaSesi,
    required this.durasiDetik,
    required this.jumlahSet,
    required this.level,
    required this.tanggal,
    this.catatan = '',
  });

  factory PlankSikuModel.fromJson(Map<String, dynamic> json) {
    return PlankSikuModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      namaSesi: json['nama_sesi']?.toString() ?? '',
      durasiDetik: int.tryParse(json['durasi_detik']?.toString() ?? '') ?? 0,
      jumlahSet: int.tryParse(json['jumlah_set']?.toString() ?? '') ?? 1,
      level: json['level']?.toString() ?? 'Pemula',
      tanggal: json['tanggal']?.toString() ?? '',
      catatan: json['catatan']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_sesi': namaSesi,
      'durasi_detik': durasiDetik,
      'jumlah_set': jumlahSet,
      'level': level,
      'tanggal': tanggal,
      'catatan': catatan,
    };
  }
}