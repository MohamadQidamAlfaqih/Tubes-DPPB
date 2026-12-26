import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/confirm_dialog.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback? onLogout;

  const ProfileScreen({super.key, this.onLogout});

  void _goBack(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Sign Out',
      content: 'Yakin ingin keluar dari akun Hidup Sehat?',
      confirmText: 'Sign Out',
    );
    if (!confirmed) return;

    await AuthService().logout();
    if (!context.mounted) return;
    if (onLogout != null) {
      onLogout!();
    } else {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String value,
    String unit = '',
    Widget? bottom,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EFE8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: iconBg,
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 3),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    unit,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (bottom != null) bottom,
        ],
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        radius: 17,
        backgroundColor: const Color(0xFFEDF2EE),
        child: Icon(icon, size: 18, color: const Color(0xFF4B5563)),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF111827),
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF6B7280)),
    );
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
          onPressed: () => _goBack(context),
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
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFD9F3DF),
              child: Icon(Icons.person, size: 19, color: Color(0xFF006B2E)),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE5EFE8), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF006B2E),
                        width: 2.2,
                      ),
                    ),
                    child: const CircleAvatar(
                      radius: 44,
                      backgroundColor: Color(0xFFD9F3DF),
                      child: Icon(Icons.person, size: 48, color: Color(0xFF006B2E)),
                    ),
                  ),
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Fitur ubah foto profil belum tersedia.'),
                            backgroundColor: Color(0xFF006B2E),
                          ),
                        );
                      },
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFF006B2E),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.edit, color: Colors.white, size: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Hidup Sehat',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Wellness Enthusiast • Jakarta, ID',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.08,
              children: [
                _buildStatCard(
                  icon: Icons.directions_walk_rounded,
                  iconBg: const Color(0xFFC6F0CD),
                  iconColor: const Color(0xFF006B2E),
                  label: 'STEPS',
                  value: '8,432',
                  bottom: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: const LinearProgressIndicator(
                          value: 0.84,
                          minHeight: 5,
                          backgroundColor: Color(0xFFE5EFE8),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF006B2E),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '84% of daily goal',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
                      ),
                    ],
                  ),
                ),
                _buildStatCard(
                  icon: Icons.water_drop_outlined,
                  iconBg: const Color(0xFFE3EFE5),
                  iconColor: const Color(0xFF006B2E),
                  label: 'WATER',
                  value: '1.8',
                  unit: 'L',
                  bottom: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: const LinearProgressIndicator(
                          value: 0.60,
                          minHeight: 5,
                          backgroundColor: Color(0xFFE5EFE8),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF006B2E),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Goal: 3.0 Liters',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
                      ),
                    ],
                  ),
                ),
                _buildStatCard(
                  icon: Icons.nightlight_round,
                  iconBg: const Color(0xFFE3EFE5),
                  iconColor: const Color(0xFF1F2937),
                  label: 'SLEEP',
                  value: '7h 20m',
                  bottom: const Row(
                    children: [
                      Icon(
                        Icons.trending_up_rounded,
                        size: 14,
                        color: Color(0xFF006B2E),
                      ),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '+12% vs last week',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF006B2E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatCard(
                  icon: Icons.local_fire_department_outlined,
                  iconBg: const Color(0xFFFDE8E8),
                  iconColor: const Color(0xFFDC2626),
                  label: 'ACTIVE',
                  value: '45',
                  unit: 'MIN',
                  bottom: Row(
                    children: List.generate(4, (i) {
                      return Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(right: 5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == 3
                              ? const Color(0xFF006B2E)
                              : const Color(0xFFD1D5DB),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'SETTINGS & SECURITY',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6B7280),
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5EFE8)),
              ),
              child: Column(
                children: [
                  _buildMenuTile(
                    icon: Icons.person_outline,
                    title: 'Personal Information',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Info akun pengguna.'),
                          backgroundColor: Color(0xFF006B2E),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 60, color: Color(0xFFE5EFE8)),
                  _buildMenuTile(
                    icon: Icons.smart_toy_outlined,
                    title: 'ChatBot AI',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Fitur ChatBot AI segera hadir.'),
                          backgroundColor: Color(0xFF006B2E),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 60, color: Color(0xFFE5EFE8)),
                  _buildMenuTile(
                    icon: Icons.groups_outlined,
                    title: 'Community',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Fitur Community segera hadir.'),
                          backgroundColor: Color(0xFF006B2E),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5EFE8)),
              ),
              child: ListTile(
                onTap: () => _handleLogout(context),
                leading: const CircleAvatar(
                  radius: 17,
                  backgroundColor: Color(0xFFFEE2E2),
                  child: Icon(
                    Icons.logout_rounded,
                    size: 18,
                    color: Color(0xFFDC2626),
                  ),
                ),
                title: const Text(
                  'Sign Out',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFDC2626),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}