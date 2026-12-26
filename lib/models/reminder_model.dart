class ReminderModel {
  final int id;
  final String judul;
  final String kategori;
  final String tanggal;
  final String jam;
  final bool aktif;
  final String catatan;

  ReminderModel({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.tanggal,
    required this.jam,
    this.aktif = true,
    this.catatan = '',
  });

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    final rawAktif = json['aktif'];
    final bool isAktif = rawAktif == true ||
        rawAktif == 1 ||
        rawAktif?.toString() == '1' ||
        rawAktif?.toString().toLowerCase() == 'true';

    return ReminderModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      judul: json['judul']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? 'Workout',
      tanggal: json['tanggal']?.toString() ?? '',
      jam: json['jam']?.toString() ?? '',
      aktif: isAktif,
      catatan: json['catatan']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'kategori': kategori,
      'tanggal': tanggal,
      'jam': jam,
      'aktif': aktif,
      'catatan': catatan,
    };
  }

  ReminderModel copyWith({bool? aktif}) {
    return ReminderModel(
      id: id,
      judul: judul,
      kategori: kategori,
      tanggal: tanggal,
      jam: jam,
      aktif: aktif ?? this.aktif,
      catatan: catatan,
    );
  }
}