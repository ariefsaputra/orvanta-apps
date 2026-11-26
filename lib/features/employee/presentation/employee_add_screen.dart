import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../tenant/models/tenant_model.dart';

enum EmployeeAddMethod {
  single('Tambah satu'),
  batch('Upload batch');

  final String title;
  const EmployeeAddMethod(this.title);
}

class EmployeeAddScreen extends StatelessWidget {
  final EmployeeAddMethod method;
  final TenantModel tenant;
  final PreferredSizeWidget appBar;
  final Widget bottomNavigationBar;

  const EmployeeAddScreen({
    super.key,
    required this.method,
    required this.tenant,
    required this.appBar,
    required this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    final isSingle = method == EmployeeAddMethod.single;
    return Scaffold(
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSingle ? 'Tambah karyawan' : 'Upload karyawan',
                  style: const TextStyle(
                    fontFamily: AppTypography.headingFont,
                    color: AppColors.textPrimary,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  isSingle
                      ? 'Tambahkan satu karyawan ke ${tenant.name}.'
                      : 'Tambahkan beberapa karyawan ke ${tenant.name}.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF6F0),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Pratinjau saja. Penambahan karyawan belum terhubung '
                          'ke sistem dan belum dapat digunakan.',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: isSingle
                      ? const _SinglePreview()
                      : const _BatchPreview(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SinglePreview extends StatelessWidget {
  const _SinglePreview();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle('Data karyawan'),
        SizedBox(height: 6),
        _Description(
          'Kolom dan persyaratan akan disesuaikan setelah kontrak sistem diverifikasi.',
        ),
        SizedBox(height: 20),
        TextField(
          enabled: false,
          decoration: InputDecoration(labelText: 'Nama karyawan'),
        ),
        SizedBox(height: 14),
        TextField(
          enabled: false,
          decoration: InputDecoration(labelText: 'Email'),
        ),
        SizedBox(height: 20),
        FilledButton(onPressed: null, child: Text('Simpan karyawan')),
      ],
    );
  }
}

class _BatchPreview extends StatelessWidget {
  const _BatchPreview();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Impor data karyawan'),
        const SizedBox(height: 6),
        const _Description(
          'Format berkas dan template akan tersedia setelah kontrak sistem diverifikasi.',
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.upload_file_outlined,
                color: AppColors.primary,
                size: 32,
              ),
              SizedBox(height: 10),
              Text(
                'Belum ada berkas dipilih',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              _Description('Pemilihan berkas belum tersedia.'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.download_outlined),
          label: const Text('Unduh template'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.attach_file_rounded),
          label: const Text('Pilih berkas'),
        ),
        const SizedBox(height: 10),
        const FilledButton(onPressed: null, child: Text('Upload karyawan')),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: AppTypography.headingFont,
        color: AppColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _Description extends StatelessWidget {
  final String text;
  const _Description(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
        height: 1.5,
      ),
    );
  }
}
