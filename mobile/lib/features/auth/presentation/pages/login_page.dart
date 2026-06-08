import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/auth_response.dart';
import '../../data/repositories/auth_repository.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../core/network/api_client.dart';
import 'register_page.dart';
import '../../../home/presentation/pages/home_page.dart';

final authRepositoryProvider = Provider((ref) {
  return AuthRepository(apiClient: ref.read(apiClientProvider));
});

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  static const Color crimsonRed = Color(0xFFB91C1C);
  static const Color ink = Color(0xFF0F0F0F);
  static const Color muted = Color(0xFF64748B);
  static const Color border = Color(0xFFE5E7EB);

  static const TextStyle inputTextStyle = TextStyle(
    color: Colors.black,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authResponse = await ref.read(authRepositoryProvider).login(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );

      if (!authResponse.isSuccess) {
        throw Exception(authResponse.message);
      }

      await _saveLoginSession(authResponse);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login berhasil'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HomePage(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login gagal: ${e.toString()}'),
          backgroundColor: crimsonRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveLoginSession(AuthResponse authResponse) async {
    final prefs = await SharedPreferences.getInstance();

    final email = authResponse.userEmail?.trim().isNotEmpty == true
        ? authResponse.userEmail!.trim()
        : _emailController.text.trim();

    await prefs.setString('email', email);
    await prefs.setString('user_email', email);
    await prefs.setBool('is_logged_in', true);

    if (authResponse.userId != null) {
      await prefs.setInt('user_id', authResponse.userId!);
      await prefs.setString('userId', authResponse.userId!.toString());
    }

    if (authResponse.userName != null &&
        authResponse.userName!.trim().isNotEmpty) {
      await prefs.setString('username', authResponse.userName!.trim());
    }

    if (authResponse.userRole != null &&
        authResponse.userRole!.trim().isNotEmpty) {
      await prefs.setString('role', authResponse.userRole!.trim());
      await prefs.setString('user_role', authResponse.userRole!.trim());
    }

    if (authResponse.token != null && authResponse.token!.trim().isNotEmpty) {
      await prefs.setString('access_token', authResponse.token!.trim());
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
        vertical: 15,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: crimsonRed, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: crimsonRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: crimsonRed, width: 1.4),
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
                      Expanded(child: _buildLeftPanel(isDesktop: true)),
                      Expanded(child: _buildRightPanel(isDesktop: true)),
                    ],
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildLeftPanel(isDesktop: false),
                        _buildRightPanel(isDesktop: false),
                      ],
                    ),
                  ),
          ),
          if (_isLoading)
            const AppLoadingWidget(
              isFullScreen: true,
              message: 'Memproses autentikasi...',
            ),
        ],
      ),
    );
  }

  Widget _buildLeftPanel({required bool isDesktop}) {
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
        color: ink,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _AuthGridPainter(),
            ),
          ),
          Positioned(
            right: -90,
            bottom: -100,
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: crimsonRed.withValues(alpha: 0.14),
                boxShadow: [
                  BoxShadow(
                    color: crimsonRed.withValues(alpha: 0.32),
                    blurRadius: 90,
                    spreadRadius: 30,
                  ),
                ],
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBrandLogo(),
              SizedBox(height: isDesktop ? 80 : 42),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 20,
                    height: 2,
                    decoration: BoxDecoration(
                      color: crimsonRed,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'AKSES AMAN',
                    style: TextStyle(
                      color: crimsonRed,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    letterSpacing: -0.7,
                  ),
                  children: [
                    TextSpan(text: 'Selamat datang\n'),
                    TextSpan(text: 'kembali di\n'),
                    TextSpan(
                      text: 'URBENG',
                      style: TextStyle(color: crimsonRed),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Masuk untuk mencari rute darurat, memberikan ulasan bengkel, '
                'atau memantau status pengajuan bengkel Anda.',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 15,
                  height: 1.7,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const SizedBox(height: 30),
              _buildFeatureStep(
                number: '1',
                text: 'Cari rute ke bengkel terdekat secara realtime',
              ),
              const SizedBox(height: 10),
              _buildFeatureStep(
                number: '2',
                text: 'Berikan ulasan dan rating bengkel',
              ),
              const SizedBox(height: 10),
              _buildFeatureStep(
                number: '3',
                text: 'Pantau status pengajuan bengkel Anda',
              ),
              if (isDesktop) ...[
                const SizedBox(height: 70),
                const Divider(color: Colors.white10, height: 32),
                const Text(
                  'Admin otomatis diarahkan ke Dashboard Verifikasi setelah proses login berhasil.',
                  style: TextStyle(
                    color: Colors.white30,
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

  Widget _buildRightPanel({required bool isDesktop}) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 56 : 28,
        vertical: isDesktop ? 48 : 36,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: isDesktop ? MainAxisSize.min : MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Masuk ke akun',
                  style: TextStyle(
                    color: ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Gunakan email dan password yang terdaftar.',
                  style: TextStyle(
                    color: muted,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'ALAMAT EMAIL',
                  style: TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 7),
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
                const SizedBox(height: 18),
                const Text(
                  'PASSWORD',
                  style: TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 7),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _handleLogin(),
                  style: inputTextStyle,
                  cursorColor: crimsonRed,
                  decoration: _inputDecoration(
                    hintText: 'Masukkan password',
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

                    if (value.length < 6) {
                      return 'Password minimal 6 karakter';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _handleLogin,
                    icon: const Icon(Icons.login_rounded, size: 20),
                    label: const Text('Login Sekarang'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: crimsonRed,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          crimsonRed.withValues(alpha: 0.45),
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
                const SizedBox(height: 24),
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
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Belum punya akun? ',
                      style: TextStyle(
                        color: muted,
                        fontSize: 13,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegisterPage(),
                          ),
                        );
                      },
                      child: const Text(
                        'Daftar di sini',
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

  Widget _buildBrandLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/urbeng_logo.png',
          height: 36,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 36,
              height: 36,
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
                  fontSize: 18,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFeatureStep({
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
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double gridSize = 40;

    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 1;

    for (double x = 0; x <= size.width; x += gridSize) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    for (double y = 0; y <= size.height; y += gridSize) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width,y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}