import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dapur_kuliner_logo.dart';
import '../../core/widgets/peakpath_atmosphere.dart';
import '../../core/widgets/pill_button.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../shell/main_shell_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isRegister = false;
  bool _obscurePassword = true;
  bool _didAutoRedirect = false;

  final _nameController = TextEditingController();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleAuthSubmit() async {
    final authRepo = context.read<AuthRepository>();
    final userRepo = context.read<UserRepository>();

    final String? error = _isRegister
        ? await authRepo.register(
            name: _nameController.text,
            email: _identifierController.text,
            password: _passwordController.text,
          )
        : await authRepo.login(
            email: _identifierController.text,
            password: _passwordController.text,
          );

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999),
          ),
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  error,
                  style: AppTypography.labelMd.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          duration: const Duration(milliseconds: 2200),
        ),
      );
      return;
    }

    final currentUser = authRepo.currentUser;
    if (currentUser != null) {
      await userRepo.syncFromAccount(currentUser);
    }
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShellScreen()),
    );
  }

  void _handleGuestDiscovery() {
    final userRepo = context.read<UserRepository>();
    userRepo.setGuestMode(true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceElevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9999),
          side: const BorderSide(color: AppColors.borderHairline),
        ),
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.secondary, size: 20),
            const SizedBox(width: 8),
            Text(
              'Membuka eksplorasi kuliner terdekat...',
              style: AppTypography.labelMd.copyWith(color: AppColors.textOnSurface),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 1800),
      ),
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShellScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = context.watch<AuthRepository>();
    if (authRepo.isLoaded &&
        authRepo.currentUser != null &&
        !_didAutoRedirect) {
      _didAutoRedirect = true;
      final userRepo = context.read<UserRepository>();
      final navigator = Navigator.of(context);
      final currentUser = authRepo.currentUser!;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await userRepo.syncFromAccount(currentUser);
        if (!mounted) return;
        navigator.pushReplacement(
          MaterialPageRoute(builder: (_) => const MainShellScreen()),
        );
      });
    }

    return Stack(
      children: [
        const Positioned.fill(child: PeakPathAtmosphereBackground()),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),

                  // Brand Logo & Header
                  const DapurKulinerLogo(size: 84, showGlow: true),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'DAPUR KULINER',
                        style: AppTypography.headlineLgMobile.copyWith(
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Eksplorasi Kuliner & UMKM Lokal Depok',
                    style: AppTypography.bodySm,
                  ),
                  const SizedBox(height: 28),

                  // Segmented Pill Switcher (Masuk / Daftar)
                  Container(
                    height: 48,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final tabWidth = (constraints.maxWidth) / 2;
                        return Stack(
                          children: [
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOutCubic,
                              left: _isRegister ? tabWidth : 0,
                              top: 0,
                              bottom: 0,
                              width: tabWidth,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(9999),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryContainer.withValues(alpha: 0.35),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => setState(() => _isRegister = false),
                                    child: Center(
                                      child: Text(
                                        'Masuk',
                                        style: AppTypography.labelLg.copyWith(
                                          color: !_isRegister
                                              ? AppColors.secondary
                                              : AppColors.textSecondaryOnSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => setState(() => _isRegister = true),
                                    child: Center(
                                      child: Text(
                                        'Daftar',
                                        style: AppTypography.labelLg.copyWith(
                                          color: _isRegister
                                              ? AppColors.secondary
                                              : AppColors.textSecondaryOnSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Form Container Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderOnSurface),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Full Name field (Register only)
                        AnimatedCrossFade(
                          duration: const Duration(milliseconds: 200),
                          crossFadeState: _isRegister
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          firstChild: const SizedBox.shrink(),
                          secondChild: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nama Lengkap',
                                style: AppTypography.labelMd.copyWith(
                                  color: AppColors.textSecondaryOnSurface,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _nameController,
                                style: AppTypography.bodyMd.copyWith(
                                  color: AppColors.textOnSurface,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Ketik nama lengkap Anda',
                                  prefixIcon: Icon(Icons.person_outline,
                                      color: AppColors.textSecondaryOnSurface,
                                      size: 20),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                          ),
                        ),

                        // Email
                        Text(
                          'Email',
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.textSecondaryOnSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _identifierController,
                          keyboardType: TextInputType.emailAddress,
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.textOnSurface,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'nama@email.com',
                            prefixIcon: Icon(Icons.mail_outline,
                                color: AppColors.textSecondaryOnSurface,
                                size: 20),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Password
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Kata Sandi',
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.textSecondaryOnSurface,
                              ),
                            ),
                            if (!_isRegister)
                              GestureDetector(
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: AppColors.surfaceElevated,
                                      content: Text(
                                        'Instruksi reset sandi telah dikirim ke kontak terdaftar.',
                                        style: AppTypography.bodySm,
                                      ),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Lupa Kata Sandi?',
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.textOnSurface,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.textOnSurface,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Minimal 6 karakter',
                            prefixIcon: const Icon(Icons.lock_outline,
                                color: AppColors.textSecondaryOnSurface,
                                size: 20),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.textSecondaryOnSurface,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Submit Button
                        PillButton(
                          text: _isRegister
                              ? 'Buat Akun Baru'
                              : 'Masuk ke Dapur Kuliner',
                          trailingIcon: Icons.arrow_forward,
                          height: 50,
                          onPressed: _handleAuthSubmit,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Guest Discovery Mode Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderOnSurface),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.borderHairline),
                              ),
                              child: const Icon(
                                Icons.explore,
                                color: AppColors.secondary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Mode Tamu',
                                        style: AppTypography.headlineSm.copyWith(
                                          color: AppColors.textOnSurface,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius: BorderRadius.circular(9999),
                                        ),
                                        child: Text(
                                          'Tanpa Akun',
                                          style: AppTypography.labelSm.copyWith(
                                            color: AppColors.secondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Cari dan jelajahi daftar menu, harga, serta kontak UMKM Dapur Kuliner di sekitarmu tanpa perlu mendaftar sekarang.',
                                    style: AppTypography.bodySm.copyWith(
                                      color: AppColors.textSecondaryOnSurface,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        PillButton(
                          text: 'Mulai Eksplorasi Kuliner (Mode Tamu)',
                          leadingIcon: Icons.restaurant,
                          trailingIcon: Icons.arrow_forward,
                          variant: PillButtonVariant.secondary,
                          height: 48,
                          onPressed: _handleGuestDiscovery,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Footnote
                  Text(
                    'Dengan melanjutkan, Anda mendukung promosi digital UMKM kuliner lokal Indonesia.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textSecondary.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
