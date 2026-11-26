import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/providers/app_initializer.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/auth/providers/auth_state.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/tenant/providers/tenant_providers.dart';
import '../features/tenant/providers/tenant_state.dart';
import 'navigation/main_navigation_screen.dart';

class OrvantaApp extends StatelessWidget {
  const OrvantaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ORVANTA HRIS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AppEntryScreen(),
    );
  }
}

class AppEntryScreen extends ConsumerStatefulWidget {
  const AppEntryScreen({super.key});

  @override
  ConsumerState<AppEntryScreen> createState() => _AppEntryScreenState();
}

class _AppEntryScreenState extends ConsumerState<AppEntryScreen> {
  bool _splashFinished = false;

  void _finishSplash(BuildContext context) {
    if (mounted) {
      setState(() => _splashFinished = true);
    }
  }

  void _retryInitialization() {
    ref.invalidate(appInitializerProvider);
    ref.read(appInitializerProvider);
  }

  @override
  Widget build(BuildContext context) {
    final initialization = ref.watch(appInitializerProvider);

    if (!_splashFinished || initialization.isLoading) {
      return SplashScreen(onFinished: _finishSplash);
    }

    if (initialization.hasError) {
      return _InitializationErrorScreen(
        message: initialization.error.toString(),
        onRetry: _retryInitialization,
      );
    }

    final authState = ref.watch(authControllerProvider);

    if (authState.status == AuthStatus.error) {
      return _InitializationErrorScreen(
        message: authState.errorMessage ?? 'Gagal memulihkan sesi.',
        onRetry: _retryInitialization,
      );
    }

    if (authState.status != AuthStatus.authenticated) {
      return const LoginScreen();
    }

    final tenantState = ref.watch(tenantControllerProvider);

    if (tenantState.status == TenantStatus.error) {
      return _InitializationErrorScreen(
        message: tenantState.errorMessage ?? 'Gagal memuat tenant.',
        onRetry: _retryInitialization,
      );
    }

    if (tenantState.status == TenantStatus.selectionRequired) {
      return const _TenantSelectionPlaceholder();
    }

    if (tenantState.status == TenantStatus.selected) {
      final tenant = tenantState.currentTenant;
      final user = authState.user;

      if (tenant == null || user == null) {
        return const Scaffold(
          body: Center(
            child: Text('Data pengguna atau tenant tidak tersedia.'),
          ),
        );
      }

      if (!tenant.canAccessAdminDashboard && !tenant.isEmployee) {
        return const Scaffold(
          body: Center(
            child: Text('Role akun belum dikenali. Hubungi administrator.'),
          ),
        );
      }

      return MainNavigationScreen(user: user, tenant: tenant);
    }

    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _InitializationErrorScreen extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _InitializationErrorScreen({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 48),
              const SizedBox(height: 16),
              const Text(
                'Tidak dapat menyiapkan aplikasi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TenantSelectionPlaceholder extends StatelessWidget {
  const _TenantSelectionPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Tenant Selection akan dibuat pada tahap berikutnya.'),
      ),
    );
  }
}
