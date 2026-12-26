import 'package:flutter/material.dart';
import '../models/jumping_jack_model.dart';
import '../services/jumping_jack_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/loading_widget.dart';

class JumpingJackScreen extends StatefulWidget {
  const JumpingJackScreen({super.key});

  @override
  State<JumpingJackScreen> createState() => _JumpingJackScreenState();
}

class _JumpingJackScreenState extends State<JumpingJackScreen> {
  final JumpingJackService _service = JumpingJackService();
  List<JumpingJackModel> _items = [];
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

  Future<void> _openForm({JumpingJackModel? existing}) async {
    final result = await showDialog<JumpingJackModel>(
      context: context,
      builder: (_) => _JumpingJackFormDialog(existing: existing),
    );
    if (result == null || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      if (existing == null) {
        await _service.create(result);
        _showSnackBar('Sesi Jumping Jack berhasil ditambahkan.');
      } else {
        await _service.update(existing.id, result);
        _showSnackBar('Sesi Jumping Jack berhasil diubah.');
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

  Future<void> _deleteItem(JumpingJackModel item) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Hapus Sesi Jumping Jack',
      content: 'Yakin ingin menghapus sesi "${item.namaSesi}"?',
    );
    if (!confirmed || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      await _service.delete(item.id);
      _showSnackBar('Sesi Jumping Jack berhasil dihapus.');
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

  Future<void> _showDetail(JumpingJackModel item) async {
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

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFB7F0BE),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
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

  Widget _buildTargetChip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildStepRow(String number, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF9CA3AF),
              ),
            ),
          ),
          const SizedBox(width: 8),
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

  Widget _buildCalloutCard({
    required IconData icon,
    required String title,
    required String body,
    required Color bg,
    required Color border,
    required Color titleColor,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: titleColor),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: titleColor,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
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
              color: Color(0xFF1F2937),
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
          SingleChildScrollView(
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
                      colors: [Color(0xFF1F2937), Color(0xFF374151)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      const Positioned(
                        right: 12,
                        bottom: 4,
                        child: Icon(
                          Icons.directions_run_rounded,
                          size: 130,
                          color: Color(0x26FFFFFF),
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
                                color: const Color(0xFF006B2E),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'KARDIO TINGGI',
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
                                color: const Color(0xFFE5E7EB),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'TANPA ALAT',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Jumping Jack',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStatCard(
                      icon: Icons.timer_outlined,
                      label: 'Durasi',
                      value: '15 Menit',
                      iconColor: const Color(0xFF006B2E),
                    ),
                    const SizedBox(width: 10),
                    _buildStatCard(
                      icon: Icons.local_fire_department_outlined,
                      label: 'Kalori',
                      value: '120 kkal',
                      iconColor: const Color(0xFF006B2E),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'TARGET OTOT',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6B7280),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildTargetChip(
                      'Seluruh Tubuh',
                      const Color(0xFFFDE6D2),
                      const Color(0xFF9A3412),
                    ),
                    _buildTargetChip(
                      'Kaki',
                      const Color(0xFFFCE2E6),
                      const Color(0xFF9F1239),
                    ),
                    _buildTargetChip(
                      'Bahu',
                      const Color(0xFFF4F1CE),
                      const Color(0xFF713F12),
                    ),
                    _buildTargetChip(
                      'Inti (Core)',
                      const Color(0xFFE0ECFC),
                      const Color(0xFF1E40AF),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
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
                _buildStepRow(
                  '01',
                  'Persiapan',
                  'Berdiri tegak dengan kaki rapat dan tangan di samping tubuh. Pastikan bahu rileks dan pandangan lurus ke depan.',
                ),
                _buildStepRow(
                  '02',
                  'Melompat Keluar',
                  'Melompatlah sambil merentangkan kaki selebar bahu dan angkat tangan ke atas kepala hingga hampir bersentuhan.',
                ),
                _buildStepRow(
                  '03',
                  'Kembali ke Posisi',
                  'Melompat kembali ke posisi awal, turunkan tangan ke samping dan rapatkan kembali kaki Anda dengan ritme konsisten.',
                ),
                const SizedBox(height: 6),
                _buildCalloutCard(
                  icon: Icons.lightbulb_outline,
                  title: 'TIPS PROFESIONAL',
                  body:
                  'Pastikan Anda mendarat dengan lembut pada bagian depan telapak kaki untuk meminimalkan dampak pada sendi lutut.',
                  bg: const Color(0xFFFCEEE4),
                  border: const Color(0xFFEBD2C2),
                  titleColor: const Color(0xFF9A3412),
                ),
                _buildCalloutCard(
                  icon: Icons.air_rounded,
                  title: 'NAPAS',
                  body:
                  'Buang napas saat melompat keluar dan tarik napas saat kembali. Jaga pernapasan tetap stabil dan berirama.',
                  bg: const Color(0xFFFCE8EC),
                  border: const Color(0xFFEBC8D0),
                  titleColor: const Color(0xFF9F1239),
                ),
                _buildCalloutCard(
                  icon: Icons.accessibility_new_rounded,
                  title: 'POSTUR',
                  body:
                  'Jaga agar otot inti Anda tetap kencang dan punggung tetap tegak selama seluruh durasi latihan untuk menghindari cedera.',
                  bg: const Color(0xFFE4F0FC),
                  border: const Color(0xFFC5DCF2),
                  titleColor: const Color(0xFF1E40AF),
                ),
                const SizedBox(height: 12),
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
                    const Expanded(
                      child: Text(
                        'Riwayat Sesi Jumping Jack',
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
          color: const Color(0xFFF4FAF5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5EFE8)),
        ),
        child: Row(
          children: [
            const Icon(Icons.cloud_off, size: 18, color: Color(0xFF6B7280)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _errorMessage!,
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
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
                        Icons.directions_run_rounded,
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

class _JumpingJackFormDialog extends StatefulWidget {
  final JumpingJackModel? existing;

  const _JumpingJackFormDialog({this.existing});

  @override
  State<_JumpingJackFormDialog> createState() => _JumpingJackFormDialogState();
}

class _JumpingJackFormDialogState extends State<_JumpingJackFormDialog> {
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
    _repetisiCtrl = TextEditingController(text: (e?.repetisi ?? 30).toString());
    _setCtrl = TextEditingController(text: (e?.jumlahSet ?? 3).toString());
    _durasiCtrl = TextEditingController(
      text: (e?.durasiDetik ?? 60).toString(),
    );
    _kaloriCtrl = TextEditingController(text: (e?.kalori ?? 50).toString());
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
        'Nama dan tanggal wajib diisi; repetisi, set, durasi harus > 0.';
      });
      return;
    }

    Navigator.pop(
      context,
      JumpingJackModel(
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
      title: Text(isEdit ? 'Ubah Jumping Jack' : 'Tambah Jumping Jack'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Sesi',
                hintText: 'Contoh: Cardio Sore',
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