import 'package:flutter/material.dart';
import '../models/pull_up_model.dart';
import '../services/pull_up_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/loading_widget.dart';

class PullUpScreen extends StatefulWidget {
  const PullUpScreen({super.key});

  @override
  State<PullUpScreen> createState() => _PullUpScreenState();
}

class _PullUpScreenState extends State<PullUpScreen> {
  final PullUpService _service = PullUpService();
  List<PullUpModel> _items = [];
  bool _isLoading = false;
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

  Future<void> _openForm({PullUpModel? existing}) async {
    final result = await showDialog<PullUpModel>(
      context: context,
      builder: (context) => _PullUpFormDialog(existing: existing),
    );
    if (result == null || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      if (existing == null) {
        await _service.create(result);
        _showSnackBar('Sesi Pull Up berhasil ditambahkan.');
      } else {
        await _service.update(existing.id, result);
        _showSnackBar('Sesi Pull Up berhasil diubah.');
      }
      await _loadData();
    } catch (e) {
      _showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteItem(PullUpModel item) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Hapus Sesi Pull Up',
      content: 'Yakin ingin menghapus sesi "${item.namaSesi}"?',
    );
    if (!confirmed || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      await _service.delete(item.id);
      _showSnackBar('Sesi Pull Up berhasil dihapus.');
      await _loadData();
    } catch (e) {
      _showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _showDetail(PullUpModel item) async {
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
              Text('Repetisi: ${detail.repetisi}x'),
              Text('Set: ${detail.jumlahSet} set'),
              Text('Durasi: ${detail.durasiDetik} detik'),
              Text('Kalori: ${detail.kalori} kkal'),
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
      _showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  Widget _buildTag(String label, {bool isPrimary = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isPrimary ? const Color(0xFFC6F0CD) : const Color(0xFFF1F5F3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isPrimary ? const Color(0xFF006B2E) : const Color(0xFF4B5563),
        ),
      ),
    );
  }

  Widget _buildMuscleBox({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFB7F0BE),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF006B2E),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF374151),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(String number, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFF006B2E),
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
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
                const SizedBox(height: 3),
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
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: Color(0xFF006B2E),
            ),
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
          RefreshIndicator(
            color: const Color(0xFF006B2E),
            onRefresh: _loadData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 165,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0D2824), Color(0xFF1F4E45)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Stack(
                      children: [
                        const Positioned(
                          right: 16,
                          bottom: 8,
                          child: Icon(
                            Icons.accessibility_new_rounded,
                            size: 120,
                            color: Color(0x26FFFFFF),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          bottom: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'UPPER BODY',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Pull Up',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildTag('STRENGTH', isPrimary: true),
                      _buildTag('8 REPS x 3 SETS'),
                      _buildTag('HIGH INTENSITY'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'OTOT YANG DILATIH',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6B7280),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildMuscleBox(
                    icon: Icons.accessibility_new_rounded,
                    title: 'Punggung',
                    subtitle: 'Latissimus Dorsi & Rhomboids',
                  ),
                  _buildMuscleBox(
                    icon: Icons.fitness_center_rounded,
                    title: 'Lengan',
                    subtitle: 'Biceps & Forearms',
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'INSTRUKSI LANGKAH-DEMI-LANGKAH',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6B7280),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildStep(
                    '01',
                    'Pegangan Bar',
                    'Genggam pull-up bar sedikit lebih lebar dari bahu dengan telapak tangan menghadap ke depan.',
                  ),
                  _buildStep(
                    '02',
                    'Posisi Gantung',
                    'Luruskan lengan, kencangkan otot inti, dan tarik bahu sedikit ke bawah menjauhi telinga.',
                  ),
                  _buildStep(
                    '03',
                    'Tarik Tubuh ke Atas',
                    'Hembuskan napas lalu tarik dada mendekati bar hingga dagu melewati ketinggian bar.',
                  ),
                  _buildStep(
                    '04',
                    'Turunkan Perlahan',
                    'Tarik napas dan turunkan tubuh secara terkontrol hingga lengan kembali lurus.',
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006B2E),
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
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF006B2E),
                        side: const BorderSide(color: Color(0xFF006B2E)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pushNamed(
                        context,
                        '/jadwal',
                        arguments: 'Pull Up',
                      ),
                      icon: const Icon(Icons.calendar_today_outlined, size: 17),
                      label: const Text(
                        'TAMBAHKAN KE JADWAL',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Riwayat Sesi Pull Up',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _openForm(),
                        icon: const Icon(
                          Icons.add,
                          size: 16,
                          color: Color(0xFF006B2E),
                        ),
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
            const Icon(Icons.cloud_off, size: 18, color: Color(0xFFDC2626)),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(0xFFEAF7EE),
                      child: Icon(
                        Icons.accessibility_new_rounded,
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
                            '${item.repetisi} rep x ${item.jumlahSet} set • ${item.kalori} kkal',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 19,
                        color: Color(0xFF006B2E),
                      ),
                      onPressed: () => _openForm(existing: item),
                    ),
                    IconButton(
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

class _PullUpFormDialog extends StatefulWidget {
  final PullUpModel? existing;

  const _PullUpFormDialog({this.existing});

  @override
  State<_PullUpFormDialog> createState() => _PullUpFormDialogState();
}

class _PullUpFormDialogState extends State<_PullUpFormDialog> {
  late final TextEditingController _namaCtrl;
  late final TextEditingController _repetisiCtrl;
  late final TextEditingController _setCtrl;
  late final TextEditingController _durasiCtrl;
  late final TextEditingController _kaloriCtrl;
  late final TextEditingController _tanggalCtrl;
  late final TextEditingController _catatanCtrl;
  String? _validationError;

  String _todayString() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _namaCtrl = TextEditingController(text: e?.namaSesi ?? '');
    _repetisiCtrl = TextEditingController(text: (e?.repetisi ?? 8).toString());
    _setCtrl = TextEditingController(text: (e?.jumlahSet ?? 3).toString());
    _durasiCtrl = TextEditingController(
      text: (e?.durasiDetik ?? 60).toString(),
    );
    _kaloriCtrl = TextEditingController(text: (e?.kalori ?? 40).toString());
    _tanggalCtrl = TextEditingController(
      text: (e?.tanggal.isNotEmpty ?? false) ? e!.tanggal : _todayString(),
    );
    _catatanCtrl = TextEditingController(text: e?.catatan ?? '');
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _repetisiCtrl.dispose();
    _setCtrl.dispose();
    _durasiCtrl.dispose();
    _kaloriCtrl.dispose();
    _tanggalCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final nama = _namaCtrl.text.trim();
    final repetisi = int.tryParse(_repetisiCtrl.text.trim()) ?? 0;
    final setCount = int.tryParse(_setCtrl.text.trim()) ?? 0;
    final durasi = int.tryParse(_durasiCtrl.text.trim()) ?? 0;
    final kalori = int.tryParse(_kaloriCtrl.text.trim()) ?? 0;
    final tanggal = _tanggalCtrl.text.trim();

    if (nama.isEmpty ||
        repetisi <= 0 ||
        setCount <= 0 ||
        durasi <= 0 ||
        tanggal.isEmpty) {
      setState(() {
        _validationError =
        'Nama dan tanggal wajib diisi; repetisi, set, durasi harus lebih dari 0.';
      });
      return;
    }

    Navigator.pop(
      context,
      PullUpModel(
        id: widget.existing?.id ?? 0,
        namaSesi: nama,
        repetisi: repetisi,
        jumlahSet: setCount,
        durasiDetik: durasi,
        kalori: kalori,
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
      title: Text(isEdit ? 'Ubah Pull Up' : 'Tambah Pull Up'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Sesi',
                hintText: 'Contoh: Back Day Pagi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _repetisiCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Repetisi',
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
                    controller: _kaloriCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Kalori',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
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