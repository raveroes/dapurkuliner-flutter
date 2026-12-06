import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/custom_image.dart';
import '../../core/widgets/dapur_kuliner_logo.dart';
import '../../core/widgets/pill_button.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  void _showToast(BuildContext context, String message) {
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
            const Icon(Icons.check_circle, color: AppColors.primaryContainer, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: AppTypography.labelMd.copyWith(color: AppColors.textOnSurface),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 2000),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBase,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Sub-nav App Bar
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.surfaceBase.withValues(alpha: 0.9),
              elevation: 0,
              leading: Center(
                child: IconButton(
                  icon: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    child: const Icon(Icons.arrow_back, size: 20, color: AppColors.textOnSurface),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              title: Column(
                children: [
                  Text(
                    'Tentang Dapur Kuliner',
                    style: AppTypography.headlineSm.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Profil & Informasi UMKM',
                    style: AppTypography.labelSm,
                  ),
                ],
              ),
              centerTitle: true,
              actions: [
                Center(
                  child: IconButton(
                    icon: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: const Icon(Icons.share, size: 18, color: AppColors.textOnSurface),
                    ),
                    onPressed: () {
                      _showToast(context, 'Tautan Dapur Kuliner siap dibagikan!');
                    },
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Hero Brand Showcase
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryContainer.withValues(alpha: 0.15),
                          ),
                        ),
                        const DapurKulinerLogo(size: 92, showGlow: true),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'DAPUR KULINER',
                          style: AppTypography.headlineLgMobile.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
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
                    const SizedBox(height: 8),
                    Text(
                      'Halo!, kami dari DAPUR KULINER. Kami menghadirkan informasi menarik seputar UMKM makanan untuk mengenalkan beragam cita rasa dan kelezatan kuliner lokal.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary, height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.secondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Eksplorasi UMKM Kuliner Lokal',
                            style: AppTypography.labelSm.copyWith(color: AppColors.textOnSurface),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Story & Philosophy Visual Card
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              const CustomImage(
                                imageUrl:
                                    'https://lh3.googleusercontent.com/aida/AEtjO1UfULK8RUipsPZp-gyGXkY0iuT9xtV1dTJevIpUpi8_kw64E0Q1u3N4Mq3i08ZjdaZtWHlgwvncBD_mA8YHu60D4pWtcx-YbJAVONJTKonJwSRC89ipRfQ4pWKv5ZKDSF5eqBOKQvYZaU2XgAUST7nFiAX6evfg9FydhgbiCJyGB7lcmW9Cqpjxk3GLvexUZmzxJKoI0Ox4BekhNOFKApcyKccf3vm-dWSdQ1Y1UevCDbO06ZvwQ1tojlU',
                                height: 160,
                                width: double.infinity,
                              ),
                              Positioned(
                                top: 12,
                                left: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceBase.withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(9999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.storefront, size: 14, color: AppColors.secondary),
                                      const SizedBox(width: 4),
                                      Text(
                                        'LATAR BELAKANG',
                                        style: AppTypography.labelSm.copyWith(
                                          color: AppColors.textPrimary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.info_outline, color: AppColors.textOnSurface, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Latar Belakang',
                                      style: AppTypography.headlineSm.copyWith(
                                        color: AppColors.textOnSurface,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Website ini kami buat bertujuan untuk mempermudah masyarakat mengenal berbagai UMKM makanan lokal yang ada di Indonesia. Melalui website ini, pengunjung dapat mengetahui informasi seputar produk kuliner yang dijual oleh pelaku UMKM. Tujuannya agar usaha kecil di bidang makanan dapat lebih dikenal luas dan mendapat dukungan dari masyarakat melalui promosi digital yang sederhana namun efektif.',
                                  style: AppTypography.bodyMd.copyWith(
                                    color: AppColors.textSecondaryOnSurface,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Impact Stats (3-Column Grid)
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard('150+', 'UMKM Terdaftar', null),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatCard('4.9', 'Rating Kurasi', Icons.star),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatCard('12k+', 'Pecinta Kuliner', null),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Visi & Misi Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.flag, color: AppColors.primaryContainer, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pemberdayaan UMKM Kuliner',
                                  style: AppTypography.headlineSm.copyWith(
                                    color: AppColors.textOnSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Tujuan kami membuat Website informasi ini yaitu untuk membantu pelaku UMKM memperluas promosi secara digital dan memudahkan masyarakat menemukan kuliner khas daerah.',
                                  style: AppTypography.bodyMd.copyWith(
                                    color: AppColors.textSecondaryOnSurface,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Interactive Community Banner
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.surfaceContainer,
                            AppColors.surfaceElevated,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF15803D),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'EKSPLORASI BERSAMA',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.textOnSurface,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Punya Rekomendasi UMKM Kuliner?',
                            style: AppTypography.headlineSm.copyWith(
                              color: AppColors.textOnSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Bantu kurator kami memperluas ragam kuliner lokal dengan merekomendasikan hidden gem di kotamu.',
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.textSecondaryOnSurface,
                            ),
                          ),
                          const SizedBox(height: 16),
                          PillButton(
                            text: '🍽️ yuk, lihat lagi',
                            height: 48,
                            onPressed: () {
                              _showToast(context, 'Formulir kurasi rekomendasi sedang disiapkan!');
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Legal & Transparency List
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                            child: Text(
                              'LEGAL & TRANSPARANSI',
                              style: AppTypography.labelSm.copyWith(letterSpacing: 0.8),
                            ),
                          ),
                          ListTile(
                            leading: const Icon(Icons.policy_outlined, color: AppColors.textSecondary),
                            title: Text('Kebijakan Privasi & Ketentuan Layanan', style: AppTypography.bodyMd),
                            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
                            onTap: () => _showToast(context, 'Membuka Kebijakan Privasi...'),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.fact_check_outlined, color: AppColors.textSecondary),
                            title: Text('Pedoman Kurasi Restoran', style: AppTypography.bodyMd),
                            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
                            onTap: () => _showToast(context, 'Membuka Pedoman Kurasi...'),
                          ),
                          const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const Icon(Icons.school, color: AppColors.secondary, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Project Akademik',
                                        style: AppTypography.labelSm.copyWith(
                                          color: AppColors.textOnSurface,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Website & aplikasi ini dikembangkan sebagai bagian dari project tugas kuliah.',
                                        style: AppTypography.bodySm.copyWith(
                                          color: AppColors.textSecondaryOnSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Copyright
                    Text(
                      '© 2025 DAPUR KULINER. Hak Cipta Dilindungi.',
                      style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData? icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: AppTypography.headlineMd.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textOnSurface,
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 4),
                Icon(icon, size: 16, color: const Color(0xFF15803D)),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(
              fontSize: 11,
              color: AppColors.textSecondaryOnSurface,
            ),
          ),
        ],
      ),
    );
  }
}
