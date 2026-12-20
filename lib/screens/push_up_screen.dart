import 'package:flutter/material.dart';
import '../widgets/info_badge.dart';

class PushUpScreen extends StatefulWidget {
  const PushUpScreen({super.key});

  @override
  State<PushUpScreen> createState() => _PushUpScreenState();
}

class _PushUpScreenState extends State<PushUpScreen> {
  static const Color _hijauUtama = Color(0xFF0A6A2C);
  static const Color _hijauMuda = Color(0xFFE3F5E7);
  static const Color _latarHalaman = Color(0xFFF1F8F2);

  // State pilihan user
  int _ototTerpilih = 0;
  String _kesulitanTerpilih = 'Sedang';
  String _peralatanTerpilih = 'Tanpa Alat';
  bool _sudahInitArg = false;

  final _daftarOtot = [
    {'nama': 'Dada', 'peran': 'Primary'},
    {'nama': 'Bahu', 'peran': 'Secondary'},
    {'nama': 'Trisep', 'peran': 'Secondary'},
  ];

  final _daftarKesulitan = [
    {
      'label': 'Normal',
      'deskripsi': 'Tempo santai, cocok untuk pemanasan & fokus teknik',
      'ikon': Icons.sentiment_satisfied_rounded,
    },
    {
      'label': 'Sedang',
      'deskripsi': 'Intensitas seimbang untuk latihan rutin harian',
      'ikon': Icons.speed_rounded,
    },
    {
      'label': 'Sulit',
      'deskripsi': 'Tempo intens & volume tinggi untuk tantangan ekstra',
      'ikon': Icons.local_fire_department_rounded,
    },
  ];

  final _daftarPeralatan = [
    {
      'label': 'Tanpa Alat',
      'deskripsi': 'Murni berat badan sendiri (bodyweight)',
      'ikon': Icons.accessibility_new_rounded,
    },
    {
      'label': 'Matras Yoga',
      'deskripsi': 'Alas nyaman untuk melindungi siku & punggung',
      'ikon': Icons.layers_rounded,
    },
    {
      'label': 'Dumbbell',
      'deskripsi': 'Tambahan beban untuk variasi kekuatan otot',
      'ikon': Icons.fitness_center_rounded,
    },
    {
      'label': 'Pull Up Bar',
      'deskripsi': 'Palang gantung untuk latihan tarik & tubuh atas',
      'ikon': Icons.height_rounded,
    },
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sudahInitArg) return;
    _sudahInitArg = true;

    final Object? arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is Map) {
      final String kesulitanAwal =
          arg['kesulitan']?.toString().toLowerCase() ?? '';
      if (kesulitanAwal == 'pemula' || kesulitanAwal == 'normal') {
        _kesulitanTerpilih = 'Normal';
      } else if (kesulitanAwal == 'menengah' || kesulitanAwal == 'sedang') {
        _kesulitanTerpilih = 'Sedang';
      } else if (kesulitanAwal == 'sulit') {
        _kesulitanTerpilih = 'Sulit';
      }

      final String alatAwal =
          arg['peralatan']?.toString().toLowerCase() ?? '';
      if (alatAwal.contains('dumbbell')) {
        _peralatanTerpilih = 'Dumbbell';
      } else if (alatAwal.contains('pull')) {
        _peralatanTerpilih = 'Pull Up Bar';
      } else if (alatAwal.contains('matras')) {
        _peralatanTerpilih = 'Matras Yoga';
      } else {
        _peralatanTerpilih = 'Tanpa Alat';
      }
    }
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  void _bukaPilihan(bool adalahKesulitan) {
    final String judulSheet = adalahKesulitan
        ? 'Pilih Tingkat Kesulitan'
        : 'Pilih Peralatan';
    final daftar = adalahKesulitan ? _daftarKesulitan : _daftarPeralatan;
    final String nilaiAktif =
    adalahKesulitan ? _kesulitanTerpilih : _peralatanTerpilih;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  judulSheet,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                ...daftar.map((item) {
                  final String label = item['label'].toString();
                  final String deskripsi = item['deskripsi'].toString();
                  final IconData ikon = item['ikon'] as IconData;
                  final bool aktif = label == nilaiAktif;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: aktif ? _hijauMuda : Colors.white,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: aktif
                              ? const Color(0xFF86EFAC)
                              : Colors.grey.shade200,
                          width: aktif ? 1.5 : 1,
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 18,
                          backgroundColor: aktif ? _hijauUtama : _hijauMuda,
                          child: Icon(
                            ikon,
                            size: 18,
                            color: aktif ? Colors.white : _hijauUtama,
                          ),
                        ),
                        title: Text(
                          label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: aktif ? _hijauUtama : Colors.black87,
                          ),
                        ),
                        subtitle: Text(
                          deskripsi,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        trailing: Icon(
                          aktif
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: aktif ? _hijauUtama : Colors.grey.shade400,
                          size: 20,
                        ),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          setState(() {
                            if (adalahKesulitan) {
                              _kesulitanTerpilih = label;
                            } else {
                              _peralatanTerpilih = label;
                            }
                          });
                          _tampilkanPesan(
                            adalahKesulitan
                                ? 'Kesulitan diubah ke: $label'
                                : 'Peralatan diubah ke: $label',
                          );
                        },
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _konfirmasiLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text('Yakin mau keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pushReplacementNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _hijauUtama,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  void _konfirmasiMulaiLatihan(String judul) {
    final String namaOtot = _daftarOtot[_ototTerpilih]['nama'] ?? '';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Mulai $judul?'),
        content: Text(
          'Fokus otot: $namaOtot\n'
              'Kesulitan: $_kesulitanTerpilih\n'
              'Peralatan: $_peralatanTerpilih\n\n'
              'Pastikan pemanasan sudah cukup. Tandai latihan ini selesai?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              if (Navigator.canPop(context)) {
                Navigator.pop(context, true);
              } else {
                _tampilkanPesan(
                  'Latihan $judul ($namaOtot - $_kesulitanTerpilih) selesai!',
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _hijauUtama,
              foregroundColor: Colors.white,
            ),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  Widget _kartuOtot(
      String nama,
      String peran,
      bool dipilih,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: dipilih ? _hijauMuda : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: dipilih ? const Color(0xFF86EFAC) : Colors.grey.shade200,
            width: dipilih ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              nama,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: dipilih ? _hijauUtama : Colors.black87,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              peran,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: dipilih ? _hijauUtama : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuLangkah(String nomor, String judul, String deskripsi) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              nomor,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _hijauUtama,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    deskripsi,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuInfo(String label, String nilai, VoidCallback onTap) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nilai,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.grey.shade500,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Object? arg = ModalRoute.of(context)?.settings.arguments;
    final Map data = arg is Map ? arg : {};

    final String judul = data['judul']?.toString() ?? 'Push Up';
    final String kategori = data['kategori']?.toString() ?? 'STRENGTH';
    final String tagKedua = _peralatanTerpilih == 'Tanpa Alat'
        ? 'BODYWEIGHT'
        : _peralatanTerpilih.toUpperCase();

    return Scaffold(
      backgroundColor: _latarHalaman,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _hijauUtama),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, '/exercise');
            }
          },
        ),
        title: const Text(
          'HIDUP SEHAT',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: GestureDetector(
              onTap: _konfirmasiLogout,
              child: ClipOval(
                child: Image.network(
                  'https://i.pravatar.cc/100?img=12',
                  width: 34,
                  height: 34,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const CircleAvatar(
                      radius: 17,
                      backgroundColor: _hijauMuda,
                      child: Icon(Icons.person, color: _hijauUtama, size: 20),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Judul Gerakan
            Text(
              judul,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),

            // Badge Kategori & Peralatan
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                InfoBadge(teks: kategori),
                InfoBadge(
                  teks: tagKedua,
                  warnaLatar: Colors.grey.shade200,
                  warnaTeks: Colors.grey.shade700,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Preview Video
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 185,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1E293B),
                    ),
                    child: Icon(
                      Icons.fitness_center,
                      size: 64,
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        _tampilkanPesan('Memutar video panduan $judul'),
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: _hijauUtama,
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Otot Yang Dilatih
            Text(
              'OTOT YANG DILATIH',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (int i = 0; i < _daftarOtot.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _kartuOtot(
                      _daftarOtot[i]['nama'] ?? '',
                      _daftarOtot[i]['peran'] ?? '',
                      _ototTerpilih == i,
                          () {
                        setState(() {
                          _ototTerpilih = i;
                        });
                        _tampilkanPesan(
                          'Fokus otot dipilih: ${_daftarOtot[i]['nama']} (${_daftarOtot[i]['peran']})',
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // Instruksi Langkah-Demi-Langkah
            Text(
              'INSTRUKSI LANGKAH-DEMI-LANGKAH',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 10),
            _kartuLangkah(
              '01',
              'Posisi Awal',
              'Mulailah dengan posisi plank, tangan diletakkan sedikit lebih lebar dari lebar bahu.',
            ),
            _kartuLangkah(
              '02',
              'Turunkan Tubuh',
              'Turunkan tubuh Anda sampai dada hampir menyentuh lantai sambil menjaga punggung tetap lurus.',
            ),
            _kartuLangkah(
              '03',
              'Dorong Ke Atas',
              'Hembuskan napas saat Anda mendorong tubuh kembali ke posisi awal dengan tangan Anda.',
            ),
            const SizedBox(height: 8),

            // Kartu Kesulitan & Peralatan (bisa di-tap)
            Row(
              children: [
                Expanded(
                  child: _kartuInfo(
                    'KESULITAN',
                    _kesulitanTerpilih,
                        () => _bukaPilihan(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _kartuInfo(
                    'PERALATAN',
                    _peralatanTerpilih,
                        () => _bukaPilihan(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Tombol Mulai Latihan
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: () => _konfirmasiMulaiLatihan(judul),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _hijauUtama,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'MULAI LATIHAN',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.bolt, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: _hijauUtama,
        unselectedItemColor: Colors.grey.shade600,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/dashboard');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/exercise');
          } else if (index == 2) {
            _tampilkanPesan('Halaman Weather belum tersedia');
          } else if (index == 3) {
            _tampilkanPesan('Halaman Schedule belum tersedia');
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Exercise',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.cloud_outlined),
            label: 'Weather',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: 'Schedule',
          ),
        ],
      ),
    );
  }
}