import 'package:absensi/app/navigation/main_navigation_screen.dart';
import 'package:absensi/app/navigation/widgets/global_bottom_navigation.dart';
import 'package:absensi/core/theme/app_theme.dart';
import 'package:absensi/features/auth/models/user_model.dart';
import 'package:absensi/features/dashboard/presentation/admin_feature_preview_screen.dart';
import 'package:absensi/features/profile/presentation/account_screen.dart';
import 'package:absensi/features/tenant/models/tenant_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const tenant = TenantModel(id: '1', name: 'Perusahaan Contoh', role: 'hr');
  const user = UserModel(name: 'Admin', email: 'admin@example.test');

  for (final page in AdminPreviewPage.values) {
    testWidgets('${page.title} supports HR navigation and unavailable state', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const MainNavigationScreen(user: user, tenant: tenant),
        ),
      );

      Future<void> openPage() async {
        await tester.ensureVisible(find.text(page.title));
        await tester.tap(find.text(page.title));
        await tester.pumpAndSettle();
      }

      await openPage();
      expect(find.byType(AdminFeaturePreviewScreen), findsOneWidget);
      expect(find.text(page.heading), findsOneWidget);
      expect(find.text(tenant.name), findsOneWidget);
      expect(
        find.text('Tampilan ini belum terhubung ke sistem.'),
        findsOneWidget,
      );
      expect(find.byType(GlobalBottomNavigation), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(AdminFeaturePreviewScreen), findsNothing);

      await openPage();
      await tester.tap(find.byTooltip('Notifikasi'));
      await tester.pumpAndSettle();
      expect(find.text('Notifikasi belum terhubung'), findsOneWidget);
      await tester.tap(find.byTooltip('Notifikasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(AccountScreen), findsOneWidget);

      await tester.tap(find.byIcon(Icons.home_outlined));
      await tester.pumpAndSettle();
      await openPage();
      await tester.tap(find.byIcon(Icons.people_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(AdminFeaturePreviewScreen), findsNothing);
      expect(find.text('Cari karyawan'), findsOneWidget);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );
    });

    testWidgets('${page.title} fits a small screen with enlarged text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
            child: AdminFeaturePreviewScreen(
              page: page,
              tenant: tenant,
              appBar: AppBar(title: Text(page.title)),
              bottomNavigationBar: const SizedBox.shrink(),
            ),
          ),
        ),
      );

      await tester.ensureVisible(find.text('Belum terhubung').last);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('employee role does not see HR preview menus', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(
          user: user,
          tenant: TenantModel(id: '1', name: 'Perusahaan', role: 'employee'),
        ),
      ),
    );

    for (final page in AdminPreviewPage.values) {
      expect(find.text(page.title), findsNothing);
    }
    expect(find.byType(AdminFeaturePreviewScreen), findsNothing);
  });
}
