import 'package:flutter/material.dart';
import '../models/jadwal_model.dart';
import '../services/auth_service.dart';
import '../services/jadwal_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/loading_widget.dart';
import 'jadwal_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final JadwalService _jadwalService = JadwalService();
  final TextEditingController _searchCtrl = TextEditingController();

  List<JadwalModel> _logs = [];
  bool _isLoading = true;
  bool _isWeekly = true;
  String? _errorMessage;
  String _query = '';

  static const _weeklyData = [
    {'label': 'Sen', 'ratio': 0.45},
    {'label': 'Sel', 'ratio': 0.62},
    {'label': 'Rab', 'ratio': 0.85},
    {'label': 'Kam', 'ratio': 0.55},
    {'label': 'Jum', 'ratio': 0.72},
    {'label': 'Sab', 'ratio': 0.40},
    {'label': 'Min', 'ratio': 0.52},
  ];

  static const _monthlyData = [
    {'label': 'M1', 'ratio': 0.60},
    {'label': 'M2', 'ratio': 0.82},
    {'label': 'M3', 'ratio': 0.70},
    {'label': 'M4', 'ratio': 0.90},
  ];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLogs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _jadwalService.getAll();
      if (!mounted) return;
      setState(() => _logs = data);
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() => _errorMessage = msg);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _reLogin() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  List<JadwalModel> get _filteredLogs {
    if (_query.isEmpty) return _logs;
    return _logs
        .where(
          (item) =>
      item.namaLatihan.toLowerCase().contains(_query.toLowerCase()) ||
          item.tanggal.toLowerCase().contains(_query.toLowerCase()),
    )
        .toList();
  }

  Future<void> _openJadwal({String? initialNama}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JadwalScreen(initialNamaLatihan: initialNama),
      ),
    );
    if (!mounted) return;
    _loadLogs();
  }

  @override
  Widget build(BuildContext context) {
    final totalMenit = _logs.fold<int>(0, (sum, item) => sum + item.durasiMenit);
    final displayMenit = totalMenit == 0 ? 45 : totalMenit;
    final filtered = _filteredLogs;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FAF5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4FAF5),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0B6B3A)),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'HIDUP SEHAT',
          style: TextStyle(
            color: Color(0xFF1F2937),
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: 1,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.pushNamed(context, '/profile'),
              child: const CircleAvatar(
                radius: 15,
                backgroundColor: Color(0xFF0B6B3A),
                child: Icon(Icons.person, color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xFF0B6B3A),
        onRefresh: _loadLogs,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Daily Wellness Journey Starts Here!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pantau progres dan riwayat latihan harianmu dengan mudah.',
                style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B6B3A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _openJadwal(initialNama: 'Latihan Baru'),
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text(
                    'Start New Activity',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchCtrl,
                onChanged: (value) => setState(() => _query = value.trim()),
                decoration: InputDecoration(
                  hintText: 'Cari latihan atau tanggal...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF6B7280),
                  ),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _query = '');
                    },
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5EFE8)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5EFE8)),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Daily Progress',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 10),
              _buildProgressCard(
                'STEPS',
                '8,432',
                '84% dari target',
                Icons.directions_walk,
                const Color(0xFF0B6B3A),
              ),
              _buildProgressCard(
                'CALORIES',
                '1,240',
                'kcal terbakar',
                Icons.local_fire_department_outlined,
                const Color(0xFFDC2626),
              ),
              _buildProgressCard(
                'MINUTES',
                '$displayMenit min',
                'Durasi aktivitas',
                Icons.timer_outlined,
                const Color(0xFF16A34A),
              ),
              const SizedBox(height: 14),
              _buildTrendCard(),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Recent Logs',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                  Text(
                    '${filtered.length} item',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildLogsList(filtered),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
    );
  }

  Widget _buildProgressCard(
      String label,
      String value,
      String subtitle,
      IconData icon,
      Color color,
      ) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5EFE8)),
      ),
      child: ListTile(
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Color(0xFF6B7280),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            Text(subtitle, style: const TextStyle(fontSize: 11)),
          ],
        ),
        trailing: CircleAvatar(
          radius: 22,
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(icon, color: color),
        ),
      ),
    );
  }

  Widget _buildTrendCard() {
    final data = _isWeekly ? _weeklyData : _monthlyData;
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5EFE8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Activity Trend',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                ChoiceChip(
                  label: const Text('Weekly', style: TextStyle(fontSize: 11)),
                  selected: _isWeekly,
                  selectedColor: const Color(0xFFBBF7D0),
                  onSelected: (_) => setState(() => _isWeekly = true),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: const Text('Monthly', style: TextStyle(fontSize: 11)),
                  selected: !_isWeekly,
                  selectedColor: const Color(0xFFBBF7D0),
                  onSelected: (_) => setState(() => _isWeekly = false),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: data.map((item) {
                  final ratio = item['ratio'] as double;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: 92 * ratio,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0B6B3A),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item['label'] as String,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogsList(List<JadwalModel> items) {
    if (_isLoading) {
      return const LoadingWidget(message: 'Mengambil aktivitas terbaru...');
    }
    if (_errorMessage != null) {
      final isUnauthorized = _errorMessage!.contains('401');
      return Card(
        elevation: 0,
        color: const Color(0xFFFEF2F2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Icon(
                Icons.error_outline,
                color: Color(0xFFDC2626),
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: _loadLogs,
                    child: const Text('Coba Lagi'),
                  ),
                  if (isUnauthorized)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0B6B3A),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _reLogin,
                      child: const Text('Login Ulang'),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    }
    if (items.isEmpty) {
      return Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFE5EFE8)),
        ),
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: Text(
              'Belum ada log aktivitas yang cocok.',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE5EFE8)),
          ),
          child: ListTile(
            onTap: () => _openJadwal(initialNama: item.namaLatihan),
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFDCFCE7),
              child: Icon(
                Icons.directions_run,
                color: Color(0xFF0B6B3A),
                size: 20,
              ),
            ),
            title: Text(
              item.namaLatihan,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${item.tanggal} • ${item.waktuMulai}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(
              '${item.durasiMenit} min',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF0B6B3A),
              ),
            ),
          ),
        );
      },
    );
  }
}