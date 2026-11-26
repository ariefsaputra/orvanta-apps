import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../organization/presentation/organization_screen.dart';
import '../../tenant/models/tenant_model.dart';

class AdminDashboardScreen extends StatelessWidget {
  final TenantModel tenant;
  final VoidCallback? onEmployeesPressed;
  final VoidCallback? onOrganizationPressed;
  final VoidCallback? onAttendancePressed;
  final VoidCallback? onReportsPressed;
  final VoidCallback? onLeavePressed;
  final VoidCallback? onOvertimePressed;
  final VoidCallback? onPayrollPressed;
  final VoidCallback? onSettingsPressed;

  /// Belum ada API dashboard terverifikasi; tanpa callback hanya animasi muat.
  final Future<void> Function()? onRefresh;

  const AdminDashboardScreen({
    super.key,
    required this.tenant,
    this.onEmployeesPressed,
    this.onOrganizationPressed,
    this.onAttendancePressed,
    this.onReportsPressed,
    this.onLeavePressed,
    this.onOvertimePressed,
    this.onPayrollPressed,
    this.onSettingsPressed,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: Colors.white,
        displacement: 56,
        onRefresh:
            onRefresh ??
            () => Future<void>.delayed(const Duration(milliseconds: 1200)),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _header(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionHeading(
                          'Ringkasan',
                          'Contoh tampilan, belum terhubung ke data.',
                        ),
                        const SizedBox(height: 14),
                        _summaryGrid(),
                        const SizedBox(height: 28),
                        _menuPanel(context),
                        const SizedBox(height: 28),
                        _activityPanel(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Nama perusahaan tampil di app bar hijau (MainNavigationScreen) bila
  // dashboard ditampilkan di dalam navigasi; standalone ditampilkan di sini.
  Widget _header() {
    const radius = BorderRadius.vertical(bottom: Radius.circular(32));
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: radius,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: CustomPaint(
          painter: const _HeaderWavePainter(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assalamu’alaikum,',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Admin HR',
                      style: TextStyle(
                        fontFamily: AppTypography.headingFont,
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.8,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Kelola data SDM perusahaan Anda dengan mudah dan efisien.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: AppTypography.headingFont,
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _summaryGrid() {
    const items = [
      _SummaryItem(
        title: 'Karyawan Aktif',
        value: '128',
        badge: '↑ +3',
        icon: Icons.groups_rounded,
        color: Color(0xFF16845B),
        tint: Color(0xFFE6F5EA),
      ),
      _SummaryItem(
        title: 'Hadir Hari Ini',
        value: '116',
        badge: '90,6%',
        icon: Icons.event_available_rounded,
        color: Color(0xFF16845B),
        tint: Color(0xFFE6F5EA),
      ),
      _SummaryItem(
        title: 'Pengajuan Cuti',
        value: '5',
        badge: 'Menunggu',
        icon: Icons.flight_rounded,
        color: Color(0xFF9A681A),
        tint: Color(0xFFFFF3DB),
      ),
      _SummaryItem(
        title: 'Payslip Terbit',
        value: '128',
        badge: 'Nov 2026',
        icon: Icons.account_balance_wallet_rounded,
        color: Color(0xFF6653A5),
        tint: Color(0xFFF0ECFC),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 4 : 2;
        final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final item in items)
              SizedBox(width: width, child: _summaryCard(item)),
          ],
        );
      },
    );
  }

  Widget _summaryCard(_SummaryItem item) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: item.tint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, color: item.color, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    item.value,
                    style: const TextStyle(
                      fontFamily: AppTypography.headingFont,
                      color: AppColors.textPrimary,
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: item.tint,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              item.badge,
              style: TextStyle(
                color: item.color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuPanel(BuildContext context) {
    const menus = [
      _MenuItem('Karyawan', Icons.people_alt_rounded),
      _MenuItem('Organisasi', Icons.account_tree_rounded),
      _MenuItem('Absensi', Icons.calendar_month_rounded),
      _MenuItem('Cuti', Icons.flight_rounded),
      _MenuItem('Lembur', Icons.access_time_rounded),
      _MenuItem('Payroll', Icons.account_balance_wallet_rounded),
      _MenuItem('Laporan', Icons.bar_chart_rounded),
      _MenuItem('Pengaturan', Icons.settings_rounded),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Menu Utama', 'Akses fitur pengelolaan SDM.'),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: _panelDecoration(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth / 4;
              return Wrap(
                runSpacing: 8,
                children: [
                  for (final item in menus)
                    SizedBox(
                      width: width,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          if (item.label == 'Karyawan' &&
                              onEmployeesPressed != null) {
                            onEmployeesPressed!();
                            return;
                          }
                          if (item.label == 'Absensi' &&
                              onAttendancePressed != null) {
                            onAttendancePressed!();
                            return;
                          }
                          if (item.label == 'Laporan' &&
                              onReportsPressed != null) {
                            onReportsPressed!();
                            return;
                          }
                          if (item.label == 'Cuti' && onLeavePressed != null) {
                            onLeavePressed!();
                            return;
                          }
                          if (item.label == 'Lembur' &&
                              onOvertimePressed != null) {
                            onOvertimePressed!();
                            return;
                          }
                          if (item.label == 'Payroll' &&
                              onPayrollPressed != null) {
                            onPayrollPressed!();
                            return;
                          }
                          if (item.label == 'Pengaturan' &&
                              onSettingsPressed != null) {
                            onSettingsPressed!();
                            return;
                          }
                          if (item.label == 'Organisasi') {
                            if (onOrganizationPressed != null) {
                              onOrganizationPressed!();
                              return;
                            }
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (context) =>
                                    OrganizationScreen(tenant: tenant),
                              ),
                            );
                            return;
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Menu ${item.label} belum diimplementasikan.',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 4,
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEDF6F0),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _activityPanel() {
    const activities = [
      _ActivityItem(
        title: 'Pengajuan cuti dari Budi Santoso',
        description: '2 menit yang lalu',
        status: 'Menunggu',
        icon: Icons.flight_rounded,
        color: Color(0xFF9A681A),
        tint: Color(0xFFFFF3DB),
      ),
      _ActivityItem(
        title: 'Karyawan baru: Siti Rahma',
        description: '30 menit yang lalu',
        status: 'Aktif',
        icon: Icons.person_add_alt_1_rounded,
        color: Color(0xFF16845B),
        tint: Color(0xFFE6F5EA),
      ),
      _ActivityItem(
        title: 'Rekap absensi harian diperbarui',
        description: '1 jam yang lalu',
        status: 'Selesai',
        icon: Icons.fact_check_rounded,
        color: Color(0xFF1686B7),
        tint: Color(0xFFE8F3FA),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          'Aktivitas Terkini',
          'Contoh tampilan, belum terhubung ke data.',
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: _panelDecoration(),
          child: Column(
            children: [
              for (var index = 0; index < activities.length; index++) ...[
                _activityRow(activities[index]),
                if (index < activities.length - 1)
                  const Divider(height: 1, color: AppColors.border),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _activityRow(_ActivityItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: item.tint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(item.icon, color: item.color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      item.description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      item.status,
                      style: TextStyle(
                        color: item.color,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _panelDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.04),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }
}

class _SummaryItem {
  final String title;
  final String value;
  final String badge;
  final IconData icon;
  final Color color;
  final Color tint;

  const _SummaryItem({
    required this.title,
    required this.value,
    required this.badge,
    required this.icon,
    required this.color,
    required this.tint,
  });
}

class _MenuItem {
  final String label;
  final IconData icon;

  const _MenuItem(this.label, this.icon);
}

class _ActivityItem {
  final String title;
  final String description;
  final String status;
  final IconData icon;
  final Color color;
  final Color tint;

  const _ActivityItem({
    required this.title,
    required this.description,
    required this.status,
    required this.icon,
    required this.color,
    required this.tint,
  });
}

class _HeaderWavePainter extends CustomPainter {
  const _HeaderWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final back = Path()
      ..moveTo(size.width * 0.45, size.height)
      ..cubicTo(
        size.width * 0.7,
        size.height * 0.95,
        size.width * 0.85,
        size.height * 0.7,
        size.width,
        size.height * 0.62,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      back,
      Paint()..color = Colors.white.withValues(alpha: 0.07),
    );

    final front = Path()
      ..moveTo(size.width * 0.65, size.height)
      ..cubicTo(
        size.width * 0.8,
        size.height * 0.9,
        size.width * 0.9,
        size.height * 0.8,
        size.width,
        size.height * 0.76,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      front,
      Paint()..color = Colors.white.withValues(alpha: 0.08),
    );
  }

  @override
  bool shouldRepaint(covariant _HeaderWavePainter oldDelegate) => false;
}
