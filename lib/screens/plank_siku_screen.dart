import 'package:flutter/material.dart';
import '../models/plank_siku_model.dart';
import '../services/plank_siku_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/loading_widget.dart';

class PlankSikuScreen extends StatefulWidget {
  const PlankSikuScreen({super.key});

  @override
  State<PlankSikuScreen> createState() => _PlankSikuScreenState();
}

class _PlankSikuScreenState extends State<PlankSikuScreen> {
  final PlankSikuService _service = PlankSikuService();
  List<PlankSikuModel> _items = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _goBack() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/exercise');
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
        isError ? const Color(0xFFDC2626) : const Color(0xFF006B2E),
      ),
    );
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _service.getAll();
      if (!mounted) return;
      setState(() => _items = data);
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() => _errorMessage = msg);
      _showSnackBar(msg, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openForm({PlankSikuModel? existing}) async {
    final result = await showDialog<PlankSikuModel>(
      context: context,
      builder: (_) => _PlankSikuFormDialog(existing: existing),
    );
    if (result == null) return;

    setState(() => _isSubmitting = true);
    try {
      if (existing == null) {
        await _service.create(result);
        _showSnackBar('Sesi Plank Siku berhasil ditambahkan.');
      } else {
        await _service.update(existing.id, result);
        _showSnackBar('Sesi Plank Siku berhasil diubah.');
      }
      await _loadData();
    } catch (e) {
      _showSnackBar(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteItem(PlankSikuModel item) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Hapus Sesi Plank Siku',
      content: 'Yakin ingin menghapus sesi "${item.namaSesi}"?',
    );
    if (!confirmed) return;

    setState(() => _isSubmitting = true);
    try {
      await _service.delete(item.id);
      _showSnackBar('Sesi Plank Siku berhasil dihapus.');
      await _loadData();
    } catch (e) {
      _showSnackBar(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _showDetail(PlankSikuModel item) async {
    try {
      final detail = await _service.getById(item.id);
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(detail.namaSesi),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Durasi: ${detail.durasiDetik} detik'),
              Text('Set: ${detail.jumlahSet} set'),
              Text('Level: ${detail.level}'),
              Text('Tanggal: ${detail.tanggal}'),
              const SizedBox(height: 8),
              Text('Catatan: ${detail.catatan.isEmpty ? '-' : detail.catatan}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } catch (e) {
      _showSnackBar(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 3.5,
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0xFF006B2E),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
          ),
        ),
      ],
    );
  }

  Widget _buildMuscleCard({
    required IconData icon,
    required String label,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7EE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFC6F0CD),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF006B2E), size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF006B2E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionCard({
    required String number,
    required String title,
    required String body,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF006B2E)),
          onPressed: _goBack,
        ),
        title: const Text(
          'HIDUP SEHAT',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF006B2E),
            letterSpacing: 0.6,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF1F2937)),
            onPressed: () => Navigator.pushNamed(context, '/reminder'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE5EFE8), height: 1),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _openForm(),
                  child: Container(
                    height: 165,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F2F24), Color(0xFF1D4E3E)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Stack(
                      children: [
                        const Positioned(
                          right: -12,
                          bottom: -12,
                          child: Icon(
                            Icons.timer_outlined,
                            size: 130,
                            color: Color(0x22FFFFFF),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF16A34A),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'INTI TUBUH',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFC6F0CD),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'MENENGAH',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF006B2E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Center(
                          child: CircleAvatar(
                            radius: 26,
                            backgroundColor: Color(0x33FFFFFF),
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Plank Siku',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 6),
                const Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.timer_outlined, size: 14, color: Color(0xFF6B7280)),
                        SizedBox(width: 4),
                        Text(
                          '45-60 Detik',
                          style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.fitness_center, size: 14, color: Color(0xFF6B7280)),
                        SizedBox(width: 4),
                        Text(
                          'Tanpa Alat',
                          style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _buildSectionHeader('Otot Yang Dilatih'),
                const SizedBox(height: 10),
                _buildMuscleCard(
                  icon: Icons.grid_view_rounded,
                  label: 'ABDOMINAL',
                  subtitle: 'Rectus Abdominis',
                ),
                _buildMuscleCard(
                  icon: Icons.shield_outlined,
                  label: 'CORE STABILITY',
                  subtitle: 'Obliques & Lower Back',
                ),
                _buildMuscleCard(
                  icon: Icons.accessibility_new,
                  label: 'SHOULDERS',
                  subtitle: 'Deltoids & Traps',
                ),
                const SizedBox(height: 16),
                _buildSectionHeader('Instruksi Langkah-demi-langkah'),
                const SizedBox(height: 10),
                _buildInstructionCard(
                  number: '01',
                  title: 'Posisi Awal',
                  body: 'Posisikan siku langsung di bawah bahu dengan lengan sejajar ke depan. Tempelkan lengan bawah dengan kuat pada matras.',
                  bgColor: const Color(0xFFFCEEE4),
                  borderColor: const Color(0xFFEBD2C2),
                ),
                _buildInstructionCard(
                  number: '02',
                  title: 'Penjajaran Tubuh',
                  body: 'Luruskan kaki ke belakang dan bertumpu pada ujung jari kaki. Pastikan tubuh membentuk garis lurus dari kepala hingga tumit.',
                  bgColor: const Color(0xFFFCE8EC),
                  borderColor: const Color(0xFFEBC8D0),
                ),
                _buildInstructionCard(
                  number: '03',
                  title: 'Aktivasi Core',
                  body: 'Kencangkan otot perut dan bokong. Jaga pinggul tetap stabil dan jangan biarkan punggung bawah melengkung atau turun.',
                  bgColor: const Color(0xFFE4F0FC),
                  borderColor: const Color(0xFFC5DCF2),
                ),
                _buildInstructionCard(
                  number: '04',
                  title: 'Pernapasan',
                  body: 'Tarik dan buang napas secara teratur dan terkontrol selama durasi latihan. Hindari menahan napas.',
                  bgColor: const Color(0xFFEEE8FA),
                  borderColor: const Color(0xFFD5C8EE),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F0CD),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFD2DCA8)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lightbulb_outline, size: 16, color: Color(0xFF3F6212)),
                          SizedBox(width: 6),
                          Text(
                            'Tips Profesional',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF365314),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Jaga pandangan Anda ke lantai sekitar 30cm di depan tangan untuk menjaga leher tetap netral. Jika terasa terlalu berat, turunkan lutut ke lantai sambil tetap menjaga punggung lurus.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _openForm(),
                    icon: const Icon(Icons.play_arrow_rounded, size: 20),
                    label: const Text(
                      'MULAI LATIHAN',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(child: _buildSectionHeader('Riwayat Sesi Plank Siku')),
                    IconButton(
                      tooltip: 'Muat ulang',
                      visualDensity: VisualDensity.compact,
                      onPressed: _loadData,
                      icon: const Icon(Icons.refresh, size: 20, color: Color(0xFF006B2E)),
                    ),
                    TextButton.icon(
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.add, size: 16, color: Color(0xFF006B2E)),
                      label: const Text(
                        'Tambah',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF006B2E),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _buildCrudList(),
              ],
            ),
          ),
          if (_isSubmitting)
            Container(
              color: Colors.black26,
              child: const LoadingWidget(message: 'Menyimpan data...'),
            ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildCrudList() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Memuat riwayat...');
    }
    if (_errorMessage != null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, size: 18, color: Color(0xFFDC2626)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _errorMessage!,
                style: const TextStyle(fontSize: 12, color: Color(0xFF7F1D1D)),
              ),
            ),
            TextButton(
              onPressed: _loadData,
              child: const Text(
                'Coba Lagi',
                style: TextStyle(fontSize: 12, color: Color(0xFF006B2E)),
              ),
            ),
          ],
        ),
      );
    }
    if (_items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF4FAF5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5EFE8)),
        ),
        child: const Text(
          'Belum ada sesi tercatat. Tekan "MULAI LATIHAN" atau "+ Tambah".',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        return Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5EFE8)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _showDetail(item),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(0xFFEAF7EE),
                      child: Icon(
                        Icons.timer_outlined,
                        size: 18,
                        color: Color(0xFF006B2E),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.namaSesi,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${item.durasiDetik} dtk x ${item.jumlahSet} set • ${item.level}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 19,
                        color: Color(0xFF006B2E),
                      ),
                      onPressed: () => _openForm(existing: item),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 19,
                        color: Color(0xFFDC2626),
                      ),
                      onPressed: () => _deleteItem(item),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PlankSikuFormDialog extends StatefulWidget {
  final PlankSikuModel? existing;

  const _PlankSikuFormDialog({this.existing});

  @override
  State<_PlankSikuFormDialog> createState() => _PlankSikuFormDialogState();
}

class _PlankSikuFormDialogState extends State<_PlankSikuFormDialog> {
  static const List<String> _levels = ['Pemula', 'Menengah', 'Lanjut'];

  late final TextEditingController _namaCtrl;
  late final TextEditingController _durasiCtrl;
  late final TextEditingController _setCtrl;
  late final TextEditingController _tanggalCtrl;
  late final TextEditingController _catatanCtrl;
  late String _level;
  String? _validationError;

  String _todayString() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _normalizeLevel(String? raw) {
    if (raw == null || raw.isEmpty) return 'Menengah';
    return _levels.firstWhere(
          (l) => l.toLowerCase() == raw.toLowerCase(),
      orElse: () => 'Menengah',
    );
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _namaCtrl = TextEditingController(text: e?.namaSesi ?? '');
    _durasiCtrl = TextEditingController(text: (e?.durasiDetik ?? 45).toString());
    _setCtrl = TextEditingController(text: (e?.jumlahSet ?? 3).toString());
    _tanggalCtrl = TextEditingController(
      text: (e?.tanggal.isNotEmpty ?? false) ? e!.tanggal : _todayString(),
    );
    _catatanCtrl = TextEditingController(text: e?.catatan ?? '');
    _level = _normalizeLevel(e?.level);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _durasiCtrl.dispose();
    _setCtrl.dispose();
    _tanggalCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final nama = _namaCtrl.text.trim();
    final durasi = int.tryParse(_durasiCtrl.text.trim()) ?? 0;
    final setCount = int.tryParse(_setCtrl.text.trim()) ?? 0;
    final tanggal = _tanggalCtrl.text.trim();

    if (nama.isEmpty || durasi <= 0 || setCount <= 0 || tanggal.isEmpty) {
      setState(() {
        _validationError =
        'Nama dan tanggal wajib diisi; durasi dan set harus > 0.';
      });
      return;
    }

    Navigator.pop(
      context,
      PlankSikuModel(
        id: widget.existing?.id ?? 0,
        namaSesi: nama,
        durasiDetik: durasi,
        jumlahSet: setCount,
        level: _level,
        tanggal: tanggal,
        catatan: _catatanCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(isEdit ? 'Ubah Plank Siku' : 'Tambah Plank Siku'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Sesi',
                hintText: 'Contoh: Plank Pagi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _durasiCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Durasi (dtk)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _setCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Set',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Level',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: _levels.map((lvl) {
                return ChoiceChip(
                  label: Text(lvl, style: const TextStyle(fontSize: 11)),
                  selected: _level == lvl,
                  selectedColor: const Color(0xFFC6F0CD),
                  onSelected: (_) => setState(() => _level = lvl),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _tanggalCtrl,
              decoration: const InputDecoration(
                labelText: 'Tanggal',
                hintText: 'YYYY-MM-DD',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _catatanCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            if (_validationError != null) ...[
              const SizedBox(height: 6),
              Text(
                _validationError!,
                style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF006B2E),
            foregroundColor: Colors.white,
          ),
          onPressed: _submit,
          child: Text(isEdit ? 'Simpan' : 'Tambah'),
        ),
      ],
    );
  }
}