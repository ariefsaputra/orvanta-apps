import 'package:material_ui/material_ui.dart';

import '../../features/auth/models/user_model.dart';
import '../../features/attendance_admin/presentation/admin_attendance_screen.dart';
import '../../features/dashboard/presentation/admin_feature_preview_screen.dart';
import '../../features/employee/presentation/employee_add_screen.dart';
import '../../features/employee/presentation/employee_list_screen.dart';
import '../../features/leave/presentation/admin_leave_screen.dart';
import '../../features/organization/presentation/organization_screen.dart';
import '../../features/organization/presentation/organization_list_screen.dart';
import '../../features/profile/presentation/account_screen.dart';
import '../../features/reports/presentation/admin_reports_screen.dart';
import '../../features/tenant/models/tenant_model.dart';
import 'widgets/app_navigation_drawer.dart';
import 'widgets/global_app_bar.dart';
import 'widgets/global_bottom_navigation.dart';
import '../../features/dashboard/presentation/admin_dashboard_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final UserModel user;
  final TenantModel tenant;

  const MainNavigationScreen({
    super.key,
    required this.user,
    required this.tenant,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  // static const Color forestGreen = Color(0xFF174E40);
  static const Color warmIvory = Color(0xFFF7F5EE);

  int _selectedIndex = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _isAdmin => widget.tenant.canAccessAdminDashboard;

  List<NavigationItem> get _navigationItems {
    if (_isAdmin) {
      return const [
        NavigationItem(
          label: 'Beranda',
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
        ),
        NavigationItem(
          label: 'Karyawan',
          icon: Icons.people_outline_rounded,
          activeIcon: Icons.people_rounded,
        ),
        NavigationItem(
          label: 'Absensi',
          icon: Icons.calendar_month_outlined,
          activeIcon: Icons.calendar_month_rounded,
        ),
        NavigationItem(
          label: 'Laporan',
          icon: Icons.bar_chart_outlined,
          activeIcon: Icons.bar_chart_rounded,
        ),
        NavigationItem(
          label: 'Akun',
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
        ),
      ];
    }

    return const [
      NavigationItem(
        label: 'Beranda',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      NavigationItem(
        label: 'Absensi',
        icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month_rounded,
      ),
      NavigationItem(
        label: 'Akun',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ];
  }

  List<Widget> get _pages {
    if (_isAdmin) {
      return [
        AdminDashboardScreen(
          tenant: widget.tenant,
          onEmployeesPressed: () => _selectTab(1),
          onOrganizationPressed: _openOrganization,
          onAttendancePressed: () => _selectTab(2),
          onReportsPressed: () => _selectTab(3),
          onLeavePressed: _openLeave,
          onOvertimePressed: () => _openAdminPreview(AdminPreviewPage.overtime),
          onPayrollPressed: () => _openAdminPreview(AdminPreviewPage.payroll),
          onSettingsPressed: () => _openAdminPreview(AdminPreviewPage.settings),
        ),
        EmployeeListScreen(
          tenant: widget.tenant,
          onAddSelected: _openEmployeeAdd,
        ),
        AdminAttendanceScreen(tenant: widget.tenant),
        AdminReportsScreen(tenant: widget.tenant),
        AccountScreen(user: widget.user, tenant: widget.tenant),
      ];
    }

    return [
      _DashboardPlaceholder(tenantName: widget.tenant.name),
      const _PagePlaceholder(title: 'Absensi'),
      AccountScreen(user: widget.user, tenant: widget.tenant),
    ];
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _openEmployeeAdd(EmployeeAddMethod method) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => EmployeeAddScreen(
          method: method,
          tenant: widget.tenant,
          appBar: _subpageAppBar(routeContext, method.title),
          bottomNavigationBar: _subpageBottomNavigation(routeContext),
        ),
      ),
    );
  }

  void _openOrganization() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => OrganizationScreen(
          tenant: widget.tenant,
          appBar: _subpageAppBar(routeContext, 'Organisasi'),
          bottomNavigationBar: _subpageBottomNavigation(routeContext),
          onSectionSelected: (category) =>
              _openOrganizationList(routeContext, category),
        ),
      ),
    );
  }

  void _openOrganizationList(
    BuildContext routeContext,
    OrganizationCategory category,
  ) {
    Navigator.of(routeContext).push(
      MaterialPageRoute<void>(
        builder: (detailContext) => OrganizationListScreen(
          category: category,
          tenant: widget.tenant,
          appBar: _subpageAppBar(detailContext, category.title),
          bottomNavigationBar: _subpageBottomNavigation(detailContext),
        ),
      ),
    );
  }

  void _openLeave() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => AdminLeaveScreen(
          tenant: widget.tenant,
          appBar: _subpageAppBar(routeContext, 'Cuti'),
          bottomNavigationBar: _subpageBottomNavigation(routeContext),
        ),
      ),
    );
  }

  void _openAdminPreview(AdminPreviewPage page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => AdminFeaturePreviewScreen(
          page: page,
          tenant: widget.tenant,
          appBar: _subpageAppBar(routeContext, page.title),
          bottomNavigationBar: _subpageBottomNavigation(routeContext),
        ),
      ),
    );
  }

  PreferredSizeWidget _subpageAppBar(BuildContext routeContext, String title) {
    return GlobalAppBar(
      title: title,
      onMenuPressed: _showMenu,
      onBackPressed: () => Navigator.of(routeContext).pop(),
    );
  }

  Widget _subpageBottomNavigation(BuildContext routeContext) {
    return GlobalBottomNavigation(
      selectedIndex: _selectedIndex,
      items: _navigationItems,
      onItemSelected: (index) {
        _returnToMainNavigation(routeContext);
        _selectTab(index);
      },
    );
  }

  void _returnToMainNavigation(BuildContext routeContext) {
    final mainRoute = ModalRoute.of(context)!;
    Navigator.of(routeContext).popUntil((route) => route == mainRoute);
  }

  void _showMenu() {
    _scaffoldKey.currentState!.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final items = _navigationItems;
    final pages = _pages;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: warmIvory,
      drawer: AppNavigationDrawer(
        user: widget.user,
        tenant: widget.tenant,
        items: items,
        selectedIndex: _selectedIndex,
        onItemSelected: _selectTab,
        shortcuts: _isAdmin
            ? [
                DrawerShortcut(
                  label: 'Organisasi',
                  icon: Icons.account_tree_outlined,
                  onPressed: _openOrganization,
                ),
                DrawerShortcut(
                  label: 'Cuti',
                  icon: Icons.flight_outlined,
                  onPressed: _openLeave,
                ),
                DrawerShortcut(
                  label: 'Lembur',
                  icon: Icons.access_time_rounded,
                  onPressed: () => _openAdminPreview(AdminPreviewPage.overtime),
                ),
                DrawerShortcut(
                  label: 'Payroll',
                  icon: Icons.account_balance_wallet_outlined,
                  onPressed: () => _openAdminPreview(AdminPreviewPage.payroll),
                ),
                DrawerShortcut(
                  label: 'Pengaturan',
                  icon: Icons.settings_outlined,
                  onPressed: () => _openAdminPreview(AdminPreviewPage.settings),
                ),
              ]
            : const [],
      ),
      appBar: GlobalAppBar(
        onMenuPressed: _showMenu,
        companyName: _isAdmin || _selectedIndex == 2
            ? widget.tenant.name
            : null,
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: GlobalBottomNavigation(
        selectedIndex: _selectedIndex,
        items: items,
        onItemSelected: _selectTab,
      ),
    );
  }
}

class _DashboardPlaceholder extends StatelessWidget {
  final String tenantName;

  const _DashboardPlaceholder({required this.tenantName});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selamat Datang!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF174E40),
            ),
          ),
          const SizedBox(height: 6),
          const Text('Kelola aktivitas SDM perusahaan Anda.'),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF174E40),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Perusahaan',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  tenantName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PagePlaceholder extends StatelessWidget {
  final String title;

  const _PagePlaceholder({required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Halaman $title',
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: forestGreen,
        ),
      ),
    );
  }

  static const Color forestGreen = Color(0xFF174E40);
}
