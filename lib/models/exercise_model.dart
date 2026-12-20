class ExerciseModel {
  final int id;
  final String judul;
  final String kategori;
  final String deskripsi;
  final String thumbnail;

  const ExerciseModel({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.deskripsi,
    required this.thumbnail,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel(
      id: json['id'] ?? 0,
      judul: json['title']?.toString() ?? 'Tanpa Judul',
      kategori: json['category']?.toString().toUpperCase() ?? 'FITNESS',
      deskripsi: json['description']?.toString() ?? '-',
      thumbnail: json['thumbnail']?.toString() ?? '',
    );
  }
}