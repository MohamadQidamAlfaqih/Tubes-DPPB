class PullUpModel {
  final int id;
  final String namaSesi;
  final int repetisi;
  final int jumlahSet;
  final int durasiDetik;
  final int kalori;
  final String tanggal;
  final String catatan;

  const PullUpModel({
    required this.id,
    required this.namaSesi,
    required this.repetisi,
    required this.jumlahSet,
    required this.durasiDetik,
    required this.kalori,
    required this.tanggal,
    required this.catatan,
  });

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  factory PullUpModel.fromJson(Map<String, dynamic> json) {
    return PullUpModel(
      id: _toInt(json['id']),
      namaSesi: (json['nama_sesi'] ?? json['nama'] ?? '').toString(),
      repetisi: _toInt(json['repetisi']),
      jumlahSet: _toInt(json['jumlah_set'] ?? json['set']),
      durasiDetik: _toInt(json['durasi_detik'] ?? json['durasi']),
      kalori: _toInt(json['kalori']),
      tanggal: (json['tanggal'] ?? '').toString(),
      catatan: (json['catatan'] ?? '').toString(),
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