import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../models/login_request.dart';
import '../providers/auth_providers.dart';
import '../providers/auth_state.dart';
import '../../tenant/providers/tenant_providers.dart';
import 'widgets/login_header.dart';
import 'widgets/login_form.dart';
import 'widgets/login_footer.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  Future<void> _handleLogin(
    WidgetRef ref,
    String email,
    String password,
    bool rememberMe,
  ) async {
    final authController = ref.read(authControllerProvider.notifier);

    await authController.login(
      LoginRequest(
        email: email,
        password: password,
        deviceName: 'ORVANTA Android',
      ),
    );

    final authState = ref.read(authControllerProvider);

    if (authState.status != AuthStatus.authenticated) {
      return;
    }

    await ref.read(tenantControllerProvider.notifier).loadTenants();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    ref.listen(authControllerProvider, (previous, next) {
      if (next.status == AuthStatus.unauthenticated &&
          next.errorMessage != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 145,
            child: CustomPaint(painter: _LoginTopWavePainter()),
          ),
          SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 12),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: LoginHeader(),
                        ),
                        const SizedBox(height: 28),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: LoginForm(
                            onLogin: (email, password, rememberMe) =>
                                _handleLogin(ref, email, password, rememberMe),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const LoginFooter(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (authState.status == AuthStatus.loading)
            const Positioned.fill(
              child: ColoredBox(
                color: Color(0x33000000),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}

class _LoginTopWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final greenPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    final sagePaint = Paint()
      ..color = AppColors.sage.withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;

    final goldPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    final greenPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.58, 0)
      ..cubicTo(
        size.width * 0.42,
        size.height * 0.55,
        size.width * 0.25,
        size.height * 0.20,
        0,
        size.height,
      )
      ..close();

    final sagePath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.76, 0)
      ..cubicTo(
        size.width * 0.55,
        size.height * 0.65,
        size.width * 0.30,
        size.height * 0.45,
        0,
        size.height * 0.95,
      )
      ..close();

    canvas.drawPath(sagePath, sagePaint);
    canvas.drawPath(greenPath, greenPaint);

    final goldPath = Path()
      ..moveTo(0, size.height * 0.95)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.20,
        size.width * 0.42,
        size.height * 0.55,
        size.width * 0.58,
        0,
      );

    canvas.drawPath(goldPath, goldPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
