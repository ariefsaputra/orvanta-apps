import 'package:absensi/app/navigation/main_navigation_screen.dart';
import 'package:absensi/core/theme/app_theme.dart';
import 'package:absensi/features/attendance_admin/presentation/admin_attendance_screen.dart';
import 'package:absensi/features/auth/models/user_model.dart';
import 'package:absensi/features/dashboard/presentation/admin_dashboard_screen.dart';
import 'package:absensi/features/tenant/models/tenant_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const tenant = TenantModel(id: '1', name: 'Perusahaan Contoh', role: 'hr');
  const user = UserModel(name: 'Admin', email: 'admin@example.test');

  testWidgets('HR can open attendance from tab and dashboard', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MainNavigationScreen(user: user, tenant: tenant),
      ),
    );

    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(AdminAttendanceScreen), findsOneWidget);
    expect(find.text('Data ringkasan belum terhubung.'), findsOneWidget);
    expect(find.text('Data absensi belum terhubung'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    final shortcut = find.descendant(
      of: find.byType(AdminDashboardScreen),
      matching: find.text('Absensi'),
    );
    await tester.ensureVisible(shortcut);
    await tester.tap(shortcut);
    await tester.pumpAndSettle();
    expect(find.byType(AdminAttendanceScreen), findsOneWidget);
  });

  testWidgets('employee role does not see the HR attendance screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(
          user: user,
          tenant: TenantModel(id: '1', name: 'Perusahaan', role: 'employee'),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(AdminAttendanceScreen), findsNothing);
    expect(find.text('Halaman Absensi'), findsOneWidget);
  });

  testWidgets('attendance screen fits small screens with enlarged text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: Scaffold(body: AdminAttendanceScreen(tenant: tenant)),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Data absensi belum terhubung'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
