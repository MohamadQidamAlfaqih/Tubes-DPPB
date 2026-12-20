import 'package:flutter/material.dart';
import '../widgets/exercise_card.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key});

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  static const Color _hijauUtama = Color(0xFF0A6A2C);
  static const Color _hijauMuda = Color(0xFFE3F5E7);
  static const Color _latarHalaman = Color(0xFFF1F8F2);

  int _aktivitasSelesai = 3;
  final int _totalTarget = 4;

  final _daftarLatihan = [
    {
      'judul': 'Push Up',
      'subjudul': '15 Menit • Menengah',
      'kategori': 'STRENGTH',
      'peralatan': 'BODYWEIGHT',
      'kesulitan': 'Menengah',
      'progress': 0.8,
      'ikon': Icons.fitness_center,
    },
    {
      'judul': 'Pull Up',
      'subjudul': '10 Menit • Sulit',
      'kategori': 'STRENGTH',
      'peralatan': 'PULL BAR',
      'kesulitan': 'Sulit',
      'progress': 0.4,
      'ikon': Icons.accessibility_new,
    },
    {
      'judul': 'Sit Up',
      'subjudul': '12 Menit • Pemula',
      'kategori': 'CORE',
      'peralatan': 'TANPA ALAT',
      'kesulitan': 'Pemula',
      'progress': 0.9,
      'ikon': Icons.self_improvement,
    },
    {
      'judul': 'Squat Dumble',
      'subjudul': '20 Menit • Menengah',
      'kategori': 'STRENGTH',
      'peralatan': 'DUMBBELL',
      'kesulitan': 'Menengah',
      'progress': 0.5,
      'ikon': Icons.directions_run,
    },
    {
      'judul': 'Plank Siku',
      'subjudul': '5 Menit • Pemula',
      'kategori': 'CORE',
      'peralatan': 'TANPA ALAT',
      'kesulitan': 'Pemula',
      'progress': 0.7,
      'ikon': Icons.timer_outlined,
    },
    {
      'judul': 'Jumping Jack',
      'subjudul': '15 Menit • Menengah',
      'kategori': 'CARDIO',
      'peralatan': 'TANPA ALAT',
      'kesulitan': 'Menengah',
      'progress': 0.6,
      'ikon': Icons.bolt,
    },
  ];

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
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

  Future<void> _bukaDetailLatihan(Map<String, Object> item) async {
    final hasil = await Navigator.pushNamed(
      context,
      '/push_up',
      arguments: Map<String, dynamic>.from(item),
    );

    if (!mounted) return;
    if (hasil == true) {
      setState(() {
        if (_aktivitasSelesai < _totalTarget) {
          _aktivitasSelesai++;
        }
      });
      _tampilkanPesan('Latihan ${item['judul']} selesai!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final double persenTarget = _aktivitasSelesai / _totalTarget;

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
              Navigator.pushReplacementNamed(context, '/dashboard');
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
            // Kartu Progress Harian
            Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding:
                const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: Column(
                  children: [
                    SizedBox(
                      width: 116,
                      height: 116,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 116,
                            height: 116,
                            child: CircularProgressIndicator(
                              value: persenTarget,
                              strokeWidth: 10,
                              strokeCap: StrokeCap.round,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                _hijauUtama,
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${(persenTarget * 100).round()}%',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                'TARGET',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade600,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Progress Harian',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$_aktivitasSelesai dari $_totalTarget aktivitas selesai hari ini',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Header Latihan Populer
            const Text(
              'Latihan Populer',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),

            // Grid 2 kolom pakai ExerciseCard
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _daftarLatihan.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 148,
              ),
              itemBuilder: (context, index) {
                final item = _daftarLatihan[index];
                return ExerciseCard(
                  judul: item['judul'].toString(),
                  subjudul: item['subjudul'].toString(),
                  progress: (item['progress'] as num).toDouble(),
                  ikon: item['ikon'] as IconData,
                  onTap: () => _bukaDetailLatihan(item),
                );
              },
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