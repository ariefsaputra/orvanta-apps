import 'package:absensi/features/dashboard/presentation/admin_dashboard_screen.dart';
import 'package:absensi/features/tenant/models/tenant_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const tenant = TenantModel(
    id: 'tenant-1',
    name: 'Perusahaan Contoh',
    role: 'hr',
  );

  testWidgets('dashboard labels sample data and keeps menu feedback', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AdminDashboardScreen(tenant: tenant)),
      ),
    );

    expect(find.text('Admin HR'), findsOneWidget);
    expect(
      find.text('Contoh tampilan, belum terhubung ke data.'),
      findsNWidgets(2),
    );

    await tester.ensureVisible(find.text('Karyawan'));
    await tester.tap(find.text('Karyawan'));
    await tester.pump();

    expect(find.text('Menu Karyawan belum diimplementasikan.'), findsOneWidget);
  });

  testWidgets('pull down shows the refresh indicator', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AdminDashboardScreen(tenant: tenant)),
      ),
    );

    await tester.fling(find.text('Admin HR'), const Offset(0, 300), 1000);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(RefreshProgressIndicator), findsNothing);
  });

  testWidgets('dashboard fits a small screen with enlarged text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: const Scaffold(body: AdminDashboardScreen(tenant: tenant)),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Aktivitas Terkini'));
    await tester.pump();

    expect(find.text('Aktivitas Terkini'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
