import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:absensi/features/auth/presentation/widgets/login_form.dart';

void main() {
  Widget createTestApp() {
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: LoginForm(onLogin: (email, password, rememberMe) async {}),
        ),
      ),
    );
  }

  testWidgets('login form displays all main elements', (tester) async {
    await tester.pumpWidget(createTestApp());

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Lupa kata sandi?'), findsOneWidget);
    expect(find.text('Gunakan Kode Tenant'), findsOneWidget);
  });

  testWidgets('password visibility can be toggled', (tester) async {
    await tester.pumpWidget(createTestApp());

    expect(
      tester.widget<EditableText>(find.byType(EditableText).last).obscureText,
      isTrue,
    );

    await tester.tap(find.byTooltip('Tampilkan kata sandi'));
    await tester.pump();

    expect(
      tester.widget<EditableText>(find.byType(EditableText).last).obscureText,
      isFalse,
    );

    await tester.tap(find.byTooltip('Sembunyikan kata sandi'));
    await tester.pump();

    expect(
      tester.widget<EditableText>(find.byType(EditableText).last).obscureText,
      isTrue,
    );
  });

  testWidgets('login form is usable on a small screen', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createTestApp());

    await tester.ensureVisible(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Masuk'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
