import 'package:flutter/material.dart';
import '../models/jadwal_model.dart';
import '../services/jadwal_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/loading_widget.dart';

class JadwalScreen extends StatefulWidget {
  final String? initialNamaLatihan;

  const JadwalScreen({super.key, this.initialNamaLatihan});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  final JadwalService _service = JadwalService();
  final TextEditingController _namaCtrl = TextEditingController();
  late final TextEditingController _tanggalCtrl;
  final TextEditingController _waktuCtrl = TextEditingController(text: '07:00');
  final TextEditingController _durasiCtrl = TextEditingController(text: '45');
  final TextEditingController _catatanCtrl = TextEditingController();

  List<JadwalModel> _items = [];
  JadwalModel? _editingItem;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  static const String _bannerUrl =
      'https://placehold.co/800x360/0B3D24/FFFFFF.png?text=Mulai+Hari+Dengan+Semangat';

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
    _namaCtrl.text = widget.initialNamaLatihan ?? '';
    _tanggalCtrl = TextEditingController(text: _todayString());
    _loadData();
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _tanggalCtrl.dispose();
    _waktuCtrl.dispose();
    _durasiCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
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

  String _formatTotalDurasi() {
    final totalMenit = _items.fold<int>(0, (sum, item) => sum + item.durasiMenit);
    final jam = totalMenit ~/ 60;
    final menit = totalMenit % 60;
    if (jam > 0) {
      return '$jam jam $menit menit';
    }
    return '$menit menit';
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

  void _fillFormForEdit(JadwalModel item) {
    setState(() {
      _editingItem = item;
      _namaCtrl.text = item.namaLatihan;
      _tanggalCtrl.text = item.tanggal;
      _waktuCtrl.text = item.waktuMulai;
      _durasiCtrl.text = item.durasiMenit.toString();
      _catatanCtrl.text = item.catatan;
    });
    _showSnackBar('Mode ubah aktif untuk "${item.namaLatihan}".');
  }

  void _resetForm() {
    setState(() {
      _editingItem = null;
      _namaCtrl.clear();
      _tanggalCtrl.text = _todayString();
      _waktuCtrl.text = '07:00';
      _durasiCtrl.text = '45';
      _catatanCtrl.clear();
    });
  }

  Future<void> _submitForm() async {
    final nama = _namaCtrl.text.trim();
    final tanggal = _tanggalCtrl.text.trim();
    final waktu = _waktuCtrl.text.trim();
    final durasi = int.tryParse(_durasiCtrl.text.trim()) ?? 0;

    if (nama.isEmpty || tanggal.isEmpty || waktu.isEmpty || durasi <= 0) {
      _showSnackBar(
        'Nama, tanggal, jam wajib diisi dan durasi harus lebih dari 0.',
        isError: true,
      );
      return;
    }

    final payload = JadwalModel(
      id: _editingItem?.id ?? 0,
      namaLatihan: nama,
      tanggal: tanggal,
      waktuMulai: waktu,
      durasiMenit: durasi,
      catatan: _catatanCtrl.text.trim(),
    );

    setState(() => _isSubmitting = true);
    try {
      if (_editingItem == null) {
        await _service.create(payload);
        _showSnackBar('Jadwal berhasil ditambahkan.');
      } else {
        await _service.update(_editingItem!.id, payload);
        _showSnackBar('Jadwal berhasil diubah.');
      }
      if (!mounted) return;
      _resetForm();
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

  Future<void> _deleteItem(JadwalModel item) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Hapus Jadwal',
      content: 'Yakin ingin menghapus jadwal "${item.namaLatihan}"?',
    );
    if (!confirmed || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      await _service.delete(item.id);
      if (!mounted) return;
      if (_editingItem?.id == item.id) _resetForm();
      _showSnackBar('Jadwal berhasil dihapus.');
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

  Future<void> _showDetail(JadwalModel item) async {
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
              Text('Tanggal: ${detail.tanggal}'),
              Text('Waktu Mulai: ${detail.waktuMulai}'),
              Text('Durasi: ${detail.durasiMenit} menit'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FAF5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4FAF5),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: CircleAvatar(
            backgroundColor: Color(0xFFDCFCE7),
            child: Icon(Icons.spa, color: Color(0xFF0B6B3A), size: 20),
          ),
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
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selamat Pagi, User',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Atur jadwal dan target olahraga harianmu di sini.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 14),
                _buildSummaryCard(),
                const SizedBox(height: 14),
                _buildBanner(),
                const SizedBox(height: 16),
                _buildScheduleForm(),
                const SizedBox(height: 14),
                _buildTipsCard(),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Sesi Latihan Terbaru',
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
                  ],
                ),
                const SizedBox(height: 6),
                _buildListSection(),
              ],
            ),
          ),
          if (_isSubmitting)
            Container(
              color: Colors.black26,
              child: const LoadingWidget(message: 'Menyimpan jadwal...'),
            ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 3),
    );
  }

  Widget _buildSummaryCard() {
    final totalMenit = _items.fold<int>(0, (sum, item) => sum + item.durasiMenit);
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
            const Row(
              children: [
                Expanded(
                  child: Text(
                    'Total Latihan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
                Icon(Icons.local_fire_department, color: Color(0xFFD97706)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _formatTotalDurasi(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0B6B3A),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL DURASI',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      Text(
                        '$totalMenit Menit',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL JADWAL',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      Text(
                        '${_items.length} Kegiatan',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        alignment: Alignment.bottomLeft,
        children: [
          Image.network(
            _bannerUrl,
            width: double.infinity,
            height: 140,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Container(
                height: 140,
                color: const Color(0xFF0B6B3A),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) => Container(
              height: 140,
              width: double.infinity,
              color: const Color(0xFF064E3B),
              child: const Icon(
                Icons.fitness_center,
                color: Colors.white54,
                size: 48,
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black54, Colors.transparent],
              ),
            ),
            child: const Text(
              'Mulailah hari\ndengan semangat!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleForm() {
    final isEdit = _editingItem != null;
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
                Expanded(
                  child: Text(
                    isEdit ? 'Edit Schedule & Details' : 'Schedule & Details',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
                if (isEdit)
                  TextButton(
                    onPressed: _resetForm,
                    child: const Text('Batal Edit'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Latihan',
                hintText: 'Contoh: Chest Day',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tanggalCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tanggal',
                      hintText: 'YYYY-MM-DD',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _waktuCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Jam Mulai',
                      hintText: '07:00',
                      border: OutlineInputBorder(),
                      isDense: true,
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
                labelText: 'Durasi (menit)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _catatanCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0B6B3A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _submitForm,
                child: Text(
                  isEdit ? 'Simpan Perubahan' : 'Simpan Jadwal',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: Color(0xFFD97706), size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tips Latihan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF92400E),
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Lakukan pemanasan 5-10 menit sebelum memulai sesi agar terhindar dari cedera otot.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF78350F)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListSection() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Mengambil data jadwal...');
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
              const Icon(
                Icons.error_outline,
                color: Color(0xFFDC2626),
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _loadData,
                child: const Text('Coba Lagi'),
              ),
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
              'Belum ada jadwal latihan. Isi form di atas untuk menambahkan.',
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
              child: Icon(
                Icons.event_note,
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
              '${item.tanggal} • ${item.waktuMulai} • ${item.durasiMenit} mnt',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Ubah',
                  icon: const Icon(
                    Icons.edit,
                    color: Color(0xFF0B6B3A),
                    size: 20,
                  ),
                  onPressed: () => _fillFormForEdit(item),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFFDC2626),
                    size: 20,
                  ),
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