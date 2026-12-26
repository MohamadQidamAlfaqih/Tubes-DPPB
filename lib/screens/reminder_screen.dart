import 'package:flutter/material.dart';
import '../models/reminder_model.dart';
import '../services/reminder_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/loading_widget.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final ReminderService _service = ReminderService();
  List<ReminderModel> _items = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  static const _settingCategories = [
    {'label': 'Workout', 'icon': Icons.fitness_center, 'color': Color(0xFF0B6B3A)},
    {'label': 'Water Intake', 'icon': Icons.water_drop_outlined, 'color': Color(0xFF0284C7)},
    {'label': 'Stretching', 'icon': Icons.accessibility_new, 'color': Color(0xFFD97706)},
    {'label': 'Istirahat', 'icon': Icons.bedtime_outlined, 'color': Color(0xFF4F46E5)},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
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

  Future<void> _openForm({ReminderModel? existing, String? defaultKategori}) async {
    final result = await showDialog<ReminderModel>(
      context: context,
      builder: (_) => _ReminderFormDialog(
        existing: existing,
        defaultKategori: defaultKategori,
      ),
    );
    if (result == null) return;

    setState(() => _isSubmitting = true);
    try {
      if (existing == null) {
        await _service.create(result);
        _showSnackBar('Reminder berhasil ditambahkan.');
      } else {
        await _service.update(existing.id, result);
        _showSnackBar('Reminder berhasil diubah.');
      }
      await _loadData();
    } catch (e) {
      _showSnackBar(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _toggleCategory(String kategori, bool newValue) async {
    final matches = _items
        .where((item) => item.kategori.toLowerCase() == kategori.toLowerCase())
        .toList();
    if (matches.isEmpty) {
      await _openForm(defaultKategori: kategori);
      return;
    }

    final toUpdate = matches.where((item) => item.aktif != newValue).toList();
    if (toUpdate.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      for (final item in toUpdate) {
        await _service.update(item.id, item.copyWith(aktif: newValue));
      }
      _showSnackBar(
        'Kategori "$kategori" ${newValue ? 'diaktifkan' : 'dinonaktifkan'}.',
      );
      await _loadData();
    } catch (e) {
      _showSnackBar(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteItem(ReminderModel item) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Hapus Reminder',
      content: 'Yakin ingin menghapus reminder "${item.judul}"?',
    );
    if (!confirmed) return;

    setState(() => _isSubmitting = true);
    try {
      await _service.delete(item.id);
      _showSnackBar('Reminder berhasil dihapus.');
      await _loadData();
    } catch (e) {
      _showSnackBar(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _showDetail(ReminderModel item) async {
    try {
      final detail = await _service.getById(item.id);
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(detail.judul),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kategori: ${detail.kategori}'),
              Text('Tanggal: ${detail.tanggal}'),
              Text('Jam: ${detail.jam}'),
              Text('Status: ${detail.aktif ? 'Aktif' : 'Nonaktif'}'),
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

  String _extractDay(String tanggal) {
    final dateOnly = tanggal.split('T').first.split(' ').first;
    final parts = dateOnly.split('-');
    if (parts.length == 3 && parts[2].isNotEmpty) return parts[2];
    return dateOnly.length >= 2 ? dateOnly.substring(0, 2) : dateOnly;
  }

  @override
  Widget build(BuildContext context) {
    final totalCount = _items.length;
    final activeCount = _items.where((e) => e.aktif).length;
    final inactiveCount = totalCount - activeCount;
    final adherencePct =
    totalCount == 0 ? 0 : ((activeCount / totalCount) * 100).round();

    return Scaffold(
      backgroundColor: const Color(0xFFF4FAF5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4FAF5),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Hidup Sehat',
          style: TextStyle(color: Color(0xFF0B6B3A), fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh, color: Color(0xFF0B6B3A)),
            onPressed: _loadData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0B6B3A),
        foregroundColor: Colors.white,
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 84),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Reminder',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Atur pengingat harian agar kebiasaan sehat tetap jalan.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard('Total Reminder', '$totalCount', const Color(0xFF0B6B3A)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatCard('Aktif', '$activeCount', const Color(0xFF16A34A)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard('Nonaktif', '$inactiveCount', const Color(0xFFDC2626)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatCard('Kepatuhan', '$adherencePct%', const Color(0xFFD97706)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildWorkoutBanner(),
                const SizedBox(height: 18),
                const Text(
                  'REMINDER SETTINGS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4B5563),
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 8),
                ..._settingCategories.map((cat) {
                  final label = cat['label'] as String;
                  final isOn = _items.any(
                        (e) =>
                    e.kategori.toLowerCase() == label.toLowerCase() &&
                        e.aktif,
                  );
                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 8),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFFE5EFE8)),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                        (cat['color'] as Color).withValues(alpha: 0.14),
                        child: Icon(
                          cat['icon'] as IconData,
                          color: cat['color'] as Color,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        label,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: Switch(
                        value: isOn,
                        activeTrackColor: const Color(0xFF0B6B3A),
                        onChanged: _isSubmitting
                            ? null
                            : (val) => _toggleCategory(label, val),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'UPCOMING REMINDERS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4B5563),
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openForm(),
                      child: const Text('+ Tambah'),
                    ),
                  ],
                ),
                _buildListSection(),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF92400E),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tetap Konsisten!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Langkah kecil yang dilakukan rutin setiap hari akan membangun kebiasaan sehat jangka panjang.',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_isSubmitting)
            Container(
              color: Colors.black26,
              child: const LoadingWidget(message: 'Memperbarui reminder...'),
            ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildStatCard(String label, String value, Color accent) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5EFE8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: accent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF065F46), Color(0xFF16A34A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Workout Pagi',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Mulai hari dengan peregangan dan latihan ringan 20 menit.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0B6B3A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => _openForm(defaultKategori: 'Workout'),
                child: const Text(
                  'Buat Pengingat',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Durasi 20 Menit',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildListSection() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Mengambil daftar reminder...');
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
              'Belum ada reminder. Tekan tombol "+" untuk menambah.',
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
            leading: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: item.aktif ? const Color(0xFFDCFCE7) : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _extractDay(item.tanggal),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: item.aktif ? const Color(0xFF0B6B3A) : const Color(0xFF6B7280),
                ),
              ),
            ),
            title: Text(
              item.judul,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${item.kategori} • ${item.jam} • ${item.aktif ? 'Aktif' : 'Nonaktif'}',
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

class _ReminderFormDialog extends StatefulWidget {
  final ReminderModel? existing;
  final String? defaultKategori;

  const _ReminderFormDialog({this.existing, this.defaultKategori});

  @override
  State<_ReminderFormDialog> createState() => _ReminderFormDialogState();
}

class _ReminderFormDialogState extends State<_ReminderFormDialog> {
  static const List<String> _categories = [
    'Workout',
    'Water Intake',
    'Stretching',
    'Istirahat',
  ];

  late final TextEditingController _judulCtrl;
  late final TextEditingController _tanggalCtrl;
  late final TextEditingController _jamCtrl;
  late final TextEditingController _catatanCtrl;
  late String _kategori;
  late bool _aktif;
  String? _validationError;

  String _todayString() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _normalizeCategory(String? raw) {
    if (raw == null || raw.isEmpty) return 'Workout';
    return _categories.firstWhere(
          (c) => c.toLowerCase() == raw.toLowerCase(),
      orElse: () => 'Workout',
    );
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _judulCtrl = TextEditingController(text: e?.judul ?? '');
    _tanggalCtrl = TextEditingController(
      text: (e?.tanggal.isNotEmpty ?? false) ? e!.tanggal : _todayString(),
    );
    _jamCtrl = TextEditingController(
      text: (e?.jam.isNotEmpty ?? false) ? e!.jam : '07:00',
    );
    _catatanCtrl = TextEditingController(text: e?.catatan ?? '');
    _kategori = _normalizeCategory(e?.kategori ?? widget.defaultKategori);
    _aktif = e?.aktif ?? true;
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _tanggalCtrl.dispose();
    _jamCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final judul = _judulCtrl.text.trim();
    final tanggal = _tanggalCtrl.text.trim();
    final jam = _jamCtrl.text.trim();

    if (judul.isEmpty || tanggal.isEmpty || jam.isEmpty) {
      setState(() {
        _validationError = 'Judul, tanggal, dan jam wajib diisi.';
      });
      return;
    }

    Navigator.pop(
      context,
      ReminderModel(
        id: widget.existing?.id ?? 0,
        judul: judul,
        kategori: _kategori,
        tanggal: tanggal,
        jam: jam,
        aktif: _aktif,
        catatan: _catatanCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(isEdit ? 'Ubah Reminder' : 'Tambah Reminder'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _judulCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul Reminder',
                hintText: 'Contoh: Minum Air',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Kategori',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _categories.map((cat) {
                return ChoiceChip(
                  label: Text(cat, style: const TextStyle(fontSize: 11)),
                  selected: _kategori == cat,
                  selectedColor: const Color(0xFFBBF7D0),
                  onSelected: (_) => setState(() => _kategori = cat),
                );
              }).toList(),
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
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _jamCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Jam',
                      hintText: '07:00',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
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
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Aktifkan Reminder'),
              activeTrackColor: const Color(0xFF0B6B3A),
              value: _aktif,
              onChanged: (val) => setState(() => _aktif = val),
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