import 'package:flutter/material.dart';
import '../models/push_up_model.dart';
import '../services/push_up_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/loading_widget.dart';

class PushUpScreen extends StatefulWidget {
  const PushUpScreen({super.key});

  @override
  State<PushUpScreen> createState() => _PushUpScreenState();
}

class _PushUpScreenState extends State<PushUpScreen> {
  final PushUpService _service = PushUpService();
  List<PushUpModel> _items = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  static const String _bannerUrl =
      'https://placehold.co/800x450/0B6B3A/FFFFFF.png?text=Push+Up';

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
        isError ? const Color(0xFFDC2626) : const Color(0xFF0B6B3A),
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

  Future<void> _openForm({PushUpModel? existing}) async {
    final result = await showDialog<PushUpModel>(
      context: context,
      builder: (_) => _PushUpFormDialog(existing: existing),
    );
    if (result == null) return;

    setState(() => _isSubmitting = true);
    try {
      if (existing == null) {
        await _service.create(result);
        _showSnackBar('Riwayat Push Up berhasil ditambahkan.');
      } else {
        await _service.update(existing.id, result);
        _showSnackBar('Riwayat Push Up berhasil diubah.');
      }
      await _loadData();
    } catch (e) {
      _showSnackBar(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteItem(PushUpModel item) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Hapus Riwayat',
      content: 'Yakin ingin menghapus "${item.namaLatihan}"?',
    );
    if (!confirmed) return;

    setState(() => _isSubmitting = true);
    try {
      await _service.delete(item.id);
      _showSnackBar('Riwayat Push Up berhasil dihapus.');
      await _loadData();
    } catch (e) {
      _showSnackBar(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _showDetail(PushUpModel item) async {
    try {
      final detail = await _service.getById(item.id);
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(detail.namaLatihan),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Repetisi: ${detail.jumlahRepetisi}x'),
              Text('Set: ${detail.jumlahSet} set'),
              Text('Durasi: ${detail.durasiDetik} detik'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FAF5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4FAF5),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0B6B3A)),
          onPressed: _goBack,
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
            child: GestureDetector(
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
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Push Up',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _buildTag('STRENGTH', const Color(0xFFDCFCE7), const Color(0xFF0B6B3A)),
                    _buildTag('BODYWEIGHT', const Color(0xFFE5EFE8), const Color(0xFF374151)),
                  ],
                ),
                const SizedBox(height: 14),
                _buildBanner(),
                const SizedBox(height: 18),
                const Text(
                  'OTOT YANG DILATIH',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4B5563),
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _buildMuscleBox('Dada', 'Pectoralis', true)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildMuscleBox('Bahu', 'Deltoid', false)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildMuscleBox('Trisep', 'Triceps', false)),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'INSTRUKSI LANGKAH-DEMI-LANGKAH',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4B5563),
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 8),
                _buildStepCard(
                  '01',
                  'Posisi Awal',
                  'Mulai dalam posisi plank dengan tangan sedikit lebih lebar dari bahu dan tubuh lurus.',
                ),
                _buildStepCard(
                  '02',
                  'Turunkan Tubuh',
                  'Tekuk siku perlahan hingga dada hampir menyentuh lantai, jaga punggung tetap lurus.',
                ),
                _buildStepCard(
                  '03',
                  'Dorong Ke Atas',
                  'Buang napas dan dorong tubuh kembali ke posisi awal tanpa mengunci siku terlalu keras.',
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _buildInfoBox('TINGKAT', 'Menengah')),
                    const SizedBox(width: 10),
                    Expanded(child: _buildInfoBox('PERALATAN', 'Tanpa Alat')),
                  ],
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
                    onPressed: () => _openForm(),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text(
                      'MULAI LATIHAN',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Riwayat Push Up',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Muat ulang',
                      onPressed: _loadData,
                      icon: const Icon(Icons.refresh, color: Color(0xFF0B6B3A)),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Tambah'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildCrudList(),
              ],
            ),
          ),
          if (_isSubmitting)
            Container(
              color: Colors.black26,
              child: const LoadingWidget(message: 'Menyimpan perubahan...'),
            ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildBanner() {
    return GestureDetector(
      onTap: () => _openForm(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.network(
              _bannerUrl,
              width: double.infinity,
              height: 185,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  height: 185,
                  color: const Color(0xFFDCFCE7),
                  child: const Center(
                    child: CircularProgressIndicator(color: Color(0xFF0B6B3A)),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) => Container(
                height: 185,
                width: double.infinity,
                color: const Color(0xFF0B6B3A),
                child: const Icon(Icons.fitness_center, color: Colors.white54, size: 56),
              ),
            ),
            CircleAvatar(
              radius: 26,
              backgroundColor: Colors.white.withValues(alpha: 0.9),
              child: const Icon(Icons.play_arrow, color: Color(0xFF0B6B3A), size: 32),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }

  Widget _buildMuscleBox(String title, String subtitle, bool highlight) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFFDCFCE7) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? const Color(0xFF86EFAC) : const Color(0xFFE5EFE8),
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: highlight ? const Color(0xFF0B6B3A) : const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }

  Widget _buildStepCard(String number, String title, String desc) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5EFE8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              number,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF0B6B3A),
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
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF4B5563),
                      height: 1.35,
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

  Widget _buildInfoBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EFE8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCrudList() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Mengambil riwayat Push Up...');
    }
    if (_errorMessage != null) {
      return Card(
        elevation: 0,
        color: const Color(0xFFFEF2F2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: Color(0xFFDC2626), size: 32),
              const SizedBox(height: 8),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 10),
              OutlinedButton(onPressed: _loadData, child: const Text('Coba Lagi')),
            ],
          ),
        ),
      );
    }
    if (_items.isEmpty) {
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
              'Belum ada riwayat Push Up. Tekan "+ Tambah" untuk mencatat.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE5EFE8)),
          ),
          child: ListTile(
            onTap: () => _showDetail(item),
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFDCFCE7),
              child: Icon(Icons.fitness_center, color: Color(0xFF0B6B3A), size: 20),
            ),
            title: Text(
              item.namaLatihan,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${item.jumlahSet} set x ${item.jumlahRepetisi} rep • ${item.durasiDetik} dtk',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Ubah',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.edit, color: Color(0xFF0B6B3A), size: 20),
                  onPressed: () => _openForm(existing: item),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626), size: 20),
                  onPressed: () => _deleteItem(item),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PushUpFormDialog extends StatefulWidget {
  final PushUpModel? existing;

  const _PushUpFormDialog({this.existing});

  @override
  State<_PushUpFormDialog> createState() => _PushUpFormDialogState();
}

class _PushUpFormDialogState extends State<_PushUpFormDialog> {
  late final TextEditingController _namaCtrl;
  late final TextEditingController _repCtrl;
  late final TextEditingController _setCtrl;
  late final TextEditingController _durasiCtrl;
  late final TextEditingController _catatanCtrl;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _namaCtrl = TextEditingController(text: e?.namaLatihan ?? 'Push Up Pagi');
    _repCtrl = TextEditingController(text: e?.jumlahRepetisi.toString() ?? '15');
    _setCtrl = TextEditingController(text: e?.jumlahSet.toString() ?? '3');
    _durasiCtrl = TextEditingController(text: e?.durasiDetik.toString() ?? '120');
    _catatanCtrl = TextEditingController(text: e?.catatan ?? '');
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _repCtrl.dispose();
    _setCtrl.dispose();
    _durasiCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final nama = _namaCtrl.text.trim();
    final rep = int.tryParse(_repCtrl.text.trim()) ?? 0;
    final setCount = int.tryParse(_setCtrl.text.trim()) ?? 0;
    final durasi = int.tryParse(_durasiCtrl.text.trim()) ?? 0;

    if (nama.isEmpty || rep <= 0 || setCount <= 0 || durasi <= 0) {
      setState(() {
        _validationError =
        'Nama wajib diisi; repetisi, set, dan durasi harus lebih dari 0.';
      });
      return;
    }

    Navigator.pop(
      context,
      PushUpModel(
        id: widget.existing?.id ?? 0,
        namaLatihan: nama,
        jumlahRepetisi: rep,
        jumlahSet: setCount,
        durasiDetik: durasi,
        catatan: _catatanCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(isEdit ? 'Ubah Riwayat Push Up' : 'Tambah Riwayat Push Up'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Latihan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _repCtrl,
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
                      labelText: 'Set',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _durasiCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Durasi (detik)',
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
              const SizedBox(height: 8),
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
            backgroundColor: const Color(0xFF0B6B3A),
            foregroundColor: Colors.white,
          ),
          onPressed: _submit,
          child: Text(isEdit ? 'Simpan' : 'Tambah'),
        ),
      ],
    );
  }
}