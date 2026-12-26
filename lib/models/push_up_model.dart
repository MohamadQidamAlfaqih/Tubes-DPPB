class PushUpModel {
  final int id;
  final String namaLatihan;
  final int jumlahRepetisi;
  final int jumlahSet;
  final int durasiDetik;
  final String catatan;

  PushUpModel({
    required this.id,
    required this.namaLatihan,
    required this.jumlahRepetisi,
    required this.jumlahSet,
    required this.durasiDetik,
    this.catatan = '',
  });

  factory PushUpModel.fromJson(Map<String, dynamic> json) {
    return PushUpModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      namaLatihan: json['nama_latihan']?.toString() ?? '',
      jumlahRepetisi: int.tryParse(json['jumlah_repetisi']?.toString() ?? '') ?? 0,
      jumlahSet: int.tryParse(json['jumlah_set']?.toString() ?? '') ?? 0,
      durasiDetik: int.tryParse(json['durasi_detik']?.toString() ?? '') ?? 0,
      catatan: json['catatan']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_latihan': namaLatihan,
      'jumlah_repetisi': jumlahRepetisi,
      'jumlah_set': jumlahSet,
      'durasi_detik': durasiDetik,
      'catatan': catatan,
    };
  }
}