import 'package:absensi/app/navigation/main_navigation_screen.dart';
import 'package:absensi/app/navigation/widgets/app_navigation_drawer.dart';
import 'package:absensi/core/theme/app_theme.dart';
import 'package:absensi/features/auth/models/user_model.dart';
import 'package:absensi/features/profile/presentation/account_screen.dart';
import 'package:absensi/features/tenant/models/tenant_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const user = UserModel(name: 'Pengguna Contoh', email: 'user@example.test');

  for (final role in ['hr', 'employee']) {
    testWidgets('$role can open account from bottom navigation and menu', (
      tester,
    ) async {
      final tenant = TenantModel(
        id: '1',
        name: 'Perusahaan Contoh',
        role: role,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MainNavigationScreen(user: user, tenant: tenant),
        ),
      );

      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(AccountScreen), findsOneWidget);
      expect(find.text(user.name), findsOneWidget);
      expect(find.text(user.email), findsOneWidget);
      expect(find.text(tenant.name), findsNWidgets(2));
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        role == 'hr' ? 4 : 2,
      );

      await tester.tap(find.byIcon(Icons.home_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Menu'));
      await tester.pumpAndSettle();
      final accountItem = find.descendant(
        of: find.byType(AppNavigationDrawer),
        matching: find.text('Akun'),
      );
      await tester.scrollUntilVisible(
        accountItem,
        160,
        scrollable: find.descendant(
          of: find.byType(AppNavigationDrawer),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(accountItem);
      await tester.pumpAndSettle();
      expect(find.byType(AccountScreen), findsOneWidget);
    });
  }

  testWidgets(
    'account fits a small screen with enlarged text and long values',
    (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.5)),
            child: Scaffold(
              body: AccountScreen(
                user: UserModel(
                  name: 'Nama Pengguna yang Cukup Panjang',
                  email: 'pengguna.yang.panjang@example.test',
                ),
                tenant: TenantModel(
                  id: '1',
                  name: 'Perusahaan dengan Nama yang Panjang',
                ),
              ),
            ),
          ),
        ),
      );

      await tester.ensureVisible(
        find.text('Perusahaan dengan Nama yang Panjang'),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}
