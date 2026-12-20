import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const Color _hijauUtama = Color(0xFF0A6A2C);
  static const Color _hijauMuda = Color(0xFFE3F5E7);
  static const Color _latarHalaman = Color(0xFFF1F8F2);

  final TextEditingController _cariController = TextEditingController();
  String _kataKunci = '';
  bool _modeWeekly = true;

  // Data grafik sederhana (nilai 0.0 - 1.0)
  final List<String> _hari = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  final List<double> _dataWeekly = [0.45, 0.65, 0.85, 0.55, 0.72, 0.38, 0.60];
  final List<double> _dataMonthly = [0.60, 0.78, 0.50, 0.90, 0.68, 0.75, 0.82];

  // 20 item untuk ListView.builder (nanti diganti data JSON dari GET API di lib/services/)
  final _recentLogs = [
    {
      'judul': 'Evening Run',
      'subjudul': '4.5 km • 32 mins',
      'nilai': '+450',
      'satuan': 'KCAL',
      'ikon': Icons.directions_run,
    },
    {
      'judul': 'Deep Sleep',
      'subjudul': '7h 20m • Good',
      'nilai': '88%',
      'satuan': 'SCORE',
      'ikon': Icons.nightlight_round,
    },
    {
      'judul': 'Hydration Target',
      'subjudul': 'Last: 15 mins ago',
      'nilai': '2.1L',
      'satuan': 'OF 3L',
      'ikon': Icons.water_drop_outlined,
    },
    ...List.generate(
      17,
          (index) => {
        'judul': 'Aktivitas Harian ${index + 4}',
        'subjudul': '${15 + index} mins • Selesai',
        'nilai': '+${120 + (index * 10)}',
        'satuan': 'KCAL',
        'ikon': Icons.fitness_center,
      },
    ),
  ];

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  void _konfirmasiLogout(String emailUser) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: Text('Yakin mau keluar dari akun $emailUser?'),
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

  Widget _kartuProgress({
    required String label,
    required String angka,
    required String keterangan,
    required Color warnaKeterangan,
    required IconData ikon,
    required Color warnaIkon,
    required Color warnaLatarIkon,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    angka,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    keterangan,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: warnaKeterangan,
                    ),
                  ),
                ],
              ),
            ),
            CircleAvatar(
              radius: 22,
              backgroundColor: warnaLatarIkon,
              child: Icon(ikon, color: warnaIkon, size: 22),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tombolTrend(String label, bool aktif, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: aktif ? _hijauUtama : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: aktif ? _hijauUtama : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: aktif ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Menerima data email yang dikirim dari LoginScreen
    final Object? arg = ModalRoute.of(context)?.settings.arguments;
    final String emailUser = arg is String && arg.isNotEmpty ? arg : 'User';

    final List<double> dataGrafik = _modeWeekly ? _dataWeekly : _dataMonthly;
    final logTersaring = _recentLogs.where((item) {
      return item['judul']
          .toString()
          .toLowerCase()
          .contains(_kataKunci.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: _latarHalaman,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _hijauUtama),
          onPressed: () => _konfirmasiLogout(emailUser),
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
              onTap: () => _konfirmasiLogout(emailUser),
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
            // Judul Utama
            const Text(
              'Your Daily Wellness Journey Starts Here!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Track your progress and hit your goals with personalized insights today.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 16),

            // Tombol Start New Activity
            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/exercise'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _hijauUtama,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Start New Activity',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Search Bar
            TextField(
              controller: _cariController,
              onChanged: (value) {
                setState(() {
                  _kataKunci = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari latihan, aktivitas, atau jadwal...',
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: _hijauUtama),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Header Daily Progress
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daily Progress',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                GestureDetector(
                  onTap: () => _tampilkanPesan('Menampilkan tren aktivitas'),
                  child: const Text(
                    'View Trends',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _hijauUtama,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 3 Kartu Progress
            _kartuProgress(
              label: 'STEPS',
              angka: '8,432',
              keterangan: '+12% vs yesterday',
              warnaKeterangan: _hijauUtama,
              ikon: Icons.directions_walk,
              warnaIkon: _hijauUtama,
              warnaLatarIkon: _hijauMuda,
            ),
            _kartuProgress(
              label: 'CALORIES',
              angka: '1,240',
              keterangan: 'Goal: 2,000',
              warnaKeterangan: Colors.grey.shade600,
              ikon: Icons.local_fire_department,
              warnaIkon: Colors.red.shade600,
              warnaLatarIkon: Colors.red.shade50,
            ),
            _kartuProgress(
              label: 'MINUTES',
              angka: '45 min',
              keterangan: 'Daily Goal Reached!',
              warnaKeterangan: _hijauUtama,
              ikon: Icons.access_time,
              warnaIkon: _hijauUtama,
              warnaLatarIkon: _hijauMuda,
            ),
            const SizedBox(height: 12),

            // Kartu Grafik Activity Trend
            Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Activity Trend',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Row(
                          children: [
                            _tombolTrend('Weekly', _modeWeekly, () {
                              setState(() => _modeWeekly = true);
                            }),
                            const SizedBox(width: 6),
                            _tombolTrend('Monthly', !_modeWeekly, () {
                              setState(() => _modeWeekly = false);
                            }),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 130,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(_hari.length, (index) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    height: 95 * dataGrafik[index],
                                    decoration: BoxDecoration(
                                      color: _hijauUtama,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _hari[index],
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Header Recent Logs
            const Text(
              'Recent Logs',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),

            // Daftar Recent Logs pakai ListView.builder
            if (logTersaring.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Aktivitas "$_kataKunci" tidak ditemukan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: logTersaring.length,
                itemBuilder: (context, index) {
                  final item = logTersaring[index];
                  return Card(
                    color: Colors.white,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.grey.shade200),
                    ),
                    child: ListTile(
                      onTap: () =>
                          _tampilkanPesan('Detail ${item['judul']} dipilih'),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: _hijauMuda,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          item['ikon'] as IconData,
                          color: _hijauUtama,
                          size: 22,
                        ),
                      ),
                      title: Text(
                        item['judul'].toString(),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        item['subjudul'].toString(),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item['nilai'].toString(),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _hijauUtama,
                            ),
                          ),
                          Text(
                            item['satuan'].toString(),
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: _hijauUtama,
        unselectedItemColor: Colors.grey.shade600,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        onTap: (index) {
          if (index == 1) {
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