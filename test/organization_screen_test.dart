import 'package:absensi/app/navigation/main_navigation_screen.dart';
import 'package:absensi/core/theme/app_theme.dart';
import 'package:absensi/features/auth/models/user_model.dart';
import 'package:absensi/features/organization/presentation/organization_screen.dart';
import 'package:absensi/features/profile/presentation/account_screen.dart';
import 'package:absensi/features/tenant/models/tenant_model.dart';
import 'package:absensi/app/navigation/widgets/global_bottom_navigation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const tenant = TenantModel(id: '1', name: 'Perusahaan Contoh', role: 'hr');
  const user = UserModel(name: 'Admin', email: 'admin@example.test');

  testWidgets('HR can open organization and return to dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MainNavigationScreen(user: user, tenant: tenant),
      ),
    );

    await tester.ensureVisible(find.text('Organisasi'));
    await tester.tap(find.text('Organisasi'));
    await tester.pumpAndSettle();

    expect(find.byType(OrganizationScreen), findsOneWidget);
    expect(find.text(tenant.name), findsOneWidget);
    expect(find.text('Daftar departemen belum terhubung.'), findsOneWidget);
    expect(find.text('Daftar jabatan belum terhubung.'), findsOneWidget);
    expect(find.byType(GlobalBottomNavigation), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(OrganizationScreen), findsNothing);
    expect(find.text('Menu Utama'), findsOneWidget);
  });

  testWidgets('bottom navigation opens the selected tab from organization', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MainNavigationScreen(user: user, tenant: tenant),
      ),
    );

    await tester.ensureVisible(find.text('Organisasi'));
    await tester.tap(find.text('Organisasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.people_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(OrganizationScreen), findsNothing);
    expect(find.text('Cari karyawan'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
  });

  testWidgets('organization opens notifications and account from navigation', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MainNavigationScreen(user: user, tenant: tenant),
      ),
    );

    await tester.ensureVisible(find.text('Organisasi'));
    await tester.tap(find.text('Organisasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi belum terhubung'), findsOneWidget);

    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(OrganizationScreen), findsNothing);
    expect(find.byType(AccountScreen), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      4,
    );
  });

  testWidgets('organization screen fits small screens with enlarged text', (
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
          child: OrganizationScreen(tenant: tenant),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Daftar jabatan belum terhubung.'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
