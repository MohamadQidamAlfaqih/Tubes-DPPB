import 'package:flutter/material.dart';
import '../models/jumping_jack_model.dart';
import '../models/plank_siku_model.dart';
import '../services/jumping_jack_service.dart';
import '../services/plank_siku_service.dart';
import '../widgets/bottom_nav_bar.dart';

class _ExerciseCardData {
  final String title;
  final String subtitle;
  final String route;
  final IconData icon;
  final double progress;

  const _ExerciseCardData({
    required this.title,
    required this.subtitle,
    required this.route,
    required this.icon,
    required this.progress,
  });
}

class _ApiLogItem {
  final int id;
  final bool isPlank;
  final String title;
  final String subtitle;
  final String badge;

  const _ApiLogItem({
    required this.id,
    required this.isPlank,
    required this.title,
    required this.subtitle,
    required this.badge,
  });
}

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key});

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final PlankSikuService _plankService = PlankSikuService();
  final JumpingJackService _jjService = JumpingJackService();

  List<_ApiLogItem> _apiItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  static const List<_ExerciseCardData> _exercises = [
    _ExerciseCardData(
      title: 'Push Up',
      subtitle: '15 Menit • Menengah',
      route: '/push-up',
      icon: Icons.open_in_full_rounded,
      progress: 0.72,
    ),
    _ExerciseCardData(
      title: 'Pull Up',
      subtitle: '10 Menit • Ahli',
      route: '/pull-up',
      icon: Icons.accessibility_new_rounded,
      progress: 0.30,
    ),
    _ExerciseCardData(
      title: 'Sit Up',
      subtitle: '12 Menit • Pemula',
      route: '/sit-up',
      icon: Icons.self_improvement_rounded,
      progress: 0.85,
    ),
    _ExerciseCardData(
      title: 'Squat Dumble',
      subtitle: '20 Menit • Menengah',
      route: '/squat',
      icon: Icons.sports_gymnastics_rounded,
      progress: 0.45,
    ),
    _ExerciseCardData(
      title: 'Plank Siku',
      subtitle: '5 Menit • Pemula',
      route: '/plank-siku',
      icon: Icons.timer_outlined,
      progress: 1.0,
    ),
    _ExerciseCardData(
      title: 'Jumping Jack',
      subtitle: '15 Menit • Menengah',
      route: '/jumping-jack',
      icon: Icons.directions_run_rounded,
      progress: 1.0,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadApiLogs();
  }

  Future<void> _loadApiLogs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final List<_ApiLogItem> combined = [];
    final List<String> errors = [];

    try {
      final List<PlankSikuModel> plankList = await _plankService.getAll();
      for (final e in plankList) {
        combined.add(
          _ApiLogItem(
            id: e.id,
            isPlank: true,
            title: e.namaSesi.isEmpty ? 'Plank Siku #${e.id}' : e.namaSesi,
            subtitle: '${e.durasiDetik} dtk • ${e.jumlahSet} set',
            badge: 'Plank',
          ),
        );
      }
    } catch (e) {
      errors.add(
        'Plank Siku: ${e.toString().replaceFirst('Exception: ', '')}',
      );
    }

    try {
      final List<JumpingJackModel> jjList = await _jjService.getAll();
      for (final e in jjList) {
        combined.add(
          _ApiLogItem(
            id: e.id,
            isPlank: false,
            title: e.namaSesi.isEmpty ? 'Jumping Jack #${e.id}' : e.namaSesi,
            subtitle: '${e.repetisi} rep • ${e.kalori} kkal',
            badge: 'Cardio',
          ),
        );
      }
    } catch (e) {
      errors.add(
        'Jumping Jack: ${e.toString().replaceFirst('Exception: ', '')}',
      );
    }

    if (!mounted) return;
    setState(() {
      _apiItems = combined;
      _errorMessage = errors.isEmpty ? null : errors.join('\n');
      _isLoading = false;
    });
  }

  Future<void> _openRoute(String route, {Object? arguments}) async {
    try {
      await Navigator.pushNamed(context, route, arguments: arguments);
      if (!mounted) return;
      _loadApiLogs();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuka halaman $route: $e'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FAF5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF006B2E)),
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
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
            letterSpacing: 0.6,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _openRoute('/profile'),
              child: const CircleAvatar(
                radius: 17,
                backgroundColor: Color(0xFFD9F3DF),
                child: Icon(
                  Icons.person,
                  size: 19,
                  color: Color(0xFF006B2E),
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE5EFE8), height: 1),
        ),
      ),
      body: RefreshIndicator(
        color: const Color(0xFF006B2E),
        onRefresh: _loadApiLogs,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE5EFE8)),
                ),
                child: const Column(
                  children: [
                    SizedBox(
                      width: 144,
                      height: 144,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 144,
                            height: 144,
                            child: CircularProgressIndicator(
                              value: 0.75,
                              strokeWidth: 11,
                              backgroundColor: Color(0xFFE8EFEA),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF006B2E),
                              ),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '75%',
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              Text(
                                'TARGET',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF6B7280),
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18),
                    Text(
                      'Progress Harian',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '3 dari 4 aktivitas selesai hari ini',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Latihan Populer',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _loadApiLogs,
                    child: const Text(
                      'Lihat Semua',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF006B2E),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _exercises.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 152,
                ),
                itemBuilder: (context, index) {
                  final item = _exercises[index];
                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _openRoute(
                        item.route,
                        arguments: item.title,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5EFE8)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFC6F0CD),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                item.icon,
                                size: 20,
                                color: const Color(0xFF006B2E),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: item.progress,
                                minHeight: 5,
                                backgroundColor: const Color(0xFFE5EFE8),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF006B2E),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Riwayat API Latihan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                  Text(
                    '${_apiItems.length} item',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF006B2E),
                    ),
                  ),
                )
              else ...[
                if (_errorMessage != null)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE5EFE8)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          color: Color(0xFF6B7280),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _loadApiLogs,
                          child: const Text(
                            'Muat Ulang',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF006B2E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_apiItems.isEmpty && _errorMessage == null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE5EFE8)),
                    ),
                    child: const Text(
                      'Belum ada sesi Plank Siku atau Jumping Jack dari API.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                    ),
                  )
                else if (_apiItems.isNotEmpty)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _apiItems.length,
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      mainAxisExtent: 92,
                    ),
                    itemBuilder: (context, index) {
                      final log = _apiItems[index];
                      return Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _openRoute(
                            log.isPlank ? '/plank-siku' : '/jumping-jack',
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border:
                              Border.all(color: const Color(0xFFE5EFE8)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  log.badge.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF006B2E),
                                  ),
                                ),
                                Text(
                                  log.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  log.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
    );
  }
}