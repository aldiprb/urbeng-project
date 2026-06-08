import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/auth_repository.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../core/network/api_client.dart';

final registerRepositoryProvider = Provider((ref) {
  return AuthRepository(apiClient: ref.read(apiClientProvider));
});

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  static const Color crimsonRed = Color(0xFFB91C1C);
  static const Color crimsonDark = Color(0xFF7F1D1D);
  static const Color ink = Color(0xFF0F0F0F);
  static const Color muted = Color(0xFF64748B);
  static const Color border = Color(0xFFE5E7EB);

  static const TextStyle inputTextStyle = TextStyle(
    color: ink,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await ref.read(registerRepositoryProvider).register(
            nama: _namaController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pendaftaran berhasil. Silakan login.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pendaftaran gagal: ${e.toString()}'),
          backgroundColor: crimsonRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        color: Color(0xFF9CA3AF),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: Icon(icon, color: muted),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFFAFAFA),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: crimsonRed,
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: crimsonRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: crimsonRed,
          width: 1.4,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= 820;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F4F2),
      body: Stack(
        children: [
          SafeArea(
            child: isDesktop
                ? Row(
                    children: [
                      Expanded(
                        child: _buildFormPanel(isDesktop: true),
                      ),
                      Expanded(
                        child: _buildBrandingPanel(isDesktop: true),
                      ),
                    ],
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildBrandingPanel(isDesktop: false),
                        _buildFormPanel(isDesktop: false),
                      ],
                    ),
                  ),
          ),
          if (_isLoading)
            const AppLoadingWidget(
              isFullScreen: true,
              message: 'Membuat akun Anda...',
            ),
        ],
      ),
    );
  }

  Widget _buildFormPanel({required bool isDesktop}) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 56 : 28,
        vertical: isDesktop ? 48 : 32,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isDesktop) ...[
                  _buildMobileBrand(),
                  const SizedBox(height: 28),
                ],
                const Text(
                  'Buat akun baru',
                  style: TextStyle(
                    color: ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Isi data di bawah untuk mulai menggunakan UrBeng.',
                  style: TextStyle(
                    color: muted,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 28),

                _buildLabel('NAMA LENGKAP'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _namaController,
                  textInputAction: TextInputAction.next,
                  style: inputTextStyle,
                  cursorColor: crimsonRed,
                  decoration: _inputDecoration(
                    hintText: 'Ketik nama lengkap Anda',
                    icon: Icons.person_outline_rounded,
                  ),
                  validator: (value) {
                    final nama = value?.trim() ?? '';

                    if (nama.isEmpty) {
                      return 'Nama wajib diisi';
                    }

                    if (nama.length < 3) {
                      return 'Nama minimal 3 karakter';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 14),

                _buildLabel('ALAMAT EMAIL'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  style: inputTextStyle,
                  cursorColor: crimsonRed,
                  decoration: _inputDecoration(
                    hintText: 'nama@email.com',
                    icon: Icons.email_outlined,
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';

                    if (email.isEmpty) {
                      return 'Alamat email wajib diisi';
                    }

                    if (!email.contains('@') || !email.contains('.')) {
                      return 'Alamat email tidak valid';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 14),

                isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildPasswordField()),
                          const SizedBox(width: 12),
                          Expanded(child: _buildConfirmPasswordField()),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildPasswordField(),
                          const SizedBox(height: 14),
                          _buildConfirmPasswordField(),
                        ],
                      ),

                const SizedBox(height: 5),

                const Text(
                  'Password minimal 8 karakter.',
                  style: TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _handleRegister,
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
                    label: const Text('Buat Akun'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ink,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: ink.withValues(alpha: 0.45),
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(child: Container(height: 1, color: border)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'ATAU',
                        style: TextStyle(
                          color: Color(0xFFD1D5DB),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    Expanded(child: Container(height: 1, color: border)),
                  ],
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Sudah punya akun? ',
                      style: TextStyle(
                        color: muted,
                        fontSize: 13,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Text(
                        'Login sekarang',
                        style: TextStyle(
                          color: crimsonRed,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('PASSWORD'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.next,
          style: inputTextStyle,
          cursorColor: crimsonRed,
          decoration: _inputDecoration(
            hintText: 'Min. 8 karakter',
            icon: Icons.lock_outline_rounded,
            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: muted,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Password wajib diisi';
            }

            if (value.length < 8) {
              return 'Password minimal 8 karakter';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildConfirmPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('KONFIRMASI'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _handleRegister(),
          style: inputTextStyle,
          cursorColor: crimsonRed,
          decoration: _inputDecoration(
            hintText: 'Ulangi password',
            icon: Icons.lock_reset_rounded,
            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              },
              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: muted,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Konfirmasi password wajib diisi';
            }

            if (value != _passwordController.text) {
              return 'Password tidak cocok';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildBrandingPanel({required bool isDesktop}) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: isDesktop ? double.infinity : 390,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 56 : 28,
        vertical: isDesktop ? 48 : 32,
      ),
      decoration: const BoxDecoration(
        color: crimsonRed,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _DotGridPainter(),
            ),
          ),
          Positioned(
            top: -80,
            left: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: crimsonDark.withValues(alpha: 0.45),
                boxShadow: [
                  BoxShadow(
                    color: crimsonDark.withValues(alpha: 0.55),
                    blurRadius: 80,
                    spreadRadius: 24,
                  ),
                ],
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWhiteBrandLogo(),
              SizedBox(height: isDesktop ? 90 : 38),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 20,
                    height: 2,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.50),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'BERGABUNG DENGAN URBENG',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.60),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Satu akun\nuntuk semua\nakses darurat',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Daftarkan bengkel Anda ke dalam peta, atau simpan riwayat ulasan perbaikan kendaraan.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.60),
                  fontSize: 15,
                  height: 1.7,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const SizedBox(height: 34),
              _buildStep(
                number: '1',
                text: 'Isi data dan buat akun baru',
              ),
              const SizedBox(height: 14),
              _buildStep(
                number: '2',
                text: 'Login dan akses seluruh fitur UrBeng',
              ),
              const SizedBox(height: 14),
              _buildStep(
                number: '3',
                text: 'Daftarkan bengkel atau cari rute terdekat',
              ),
              if (isDesktop) ...[
                const SizedBox(height: 70),
                Divider(
                  color: Colors.white.withValues(alpha: 0.15),
                  height: 32,
                ),
                Text(
                  'Role akun baru secara default adalah user. Admin mengatur role langsung via database.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.35),
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ] else ...[
                const SizedBox(height: 24),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: muted,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildMobileBrand() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/urbeng_logo.png',
          height: 32,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: crimsonRed,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: const Text(
                'U',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildWhiteBrandLogo() {
    return Image.asset(
      'assets/images/urbeng_logo.png',
      height: 36,
      fit: BoxFit.contain,
      color: Colors.white,
      errorBuilder: (context, error, stackTrace) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ),
              alignment: Alignment.center,
              child: const Text(
                'U',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'URBENG',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStep({
    required String number,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.15),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.20),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double spacing = 28;

    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    for (double x = 0; x <= size.width; x += spacing) {
      for (double y = 0; y <= size.height; y += spacing) {
        canvas.drawCircle(
          Offset(x, y),
          1,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}