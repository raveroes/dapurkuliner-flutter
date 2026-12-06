import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/custom_image.dart';
import '../../core/widgets/dapur_kuliner_logo.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/shimmer_skeleton.dart';
import '../../core/widgets/top_toast.dart';
import '../../data/models/menu_item.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/menu_repository.dart';
import '../../data/repositories/review_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../about/about_screen.dart';
import '../auth/auth_screen.dart';
import 'widgets/edit_profile_modal.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoggingOut = false;

  void _handleLogout() async {
    setState(() => _isLoggingOut = true);
    final authRepo = context.read<AuthRepository>();
    final userRepo = context.read<UserRepository>();
    await authRepo.logout();
    await userRepo.clearSession();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (route) => false,
    );
  }

  void _showEditProfileModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const EditProfileModal(),
    );
  }

  void _showMenuItemDetailModal(MenuItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: AppColors.borderHairline)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          Hero(
                            tag: 'profile_menu_${item.id}',
                            child: CustomImage(
                              imageUrl: item.imageUrl,
                              height: 220,
                              width: double.infinity,
                            ),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceBase.withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(9999),
                                border: Border.all(color: AppColors.borderHairline),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: item.isAvailable ? AppColors.success : AppColors.error,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    item.isAvailable ? 'Tersedia' : 'Habis',
                                    style: AppTypography.labelSm.copyWith(
                                      color: item.isAvailable ? AppColors.success : AppColors.error,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLowest.withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(9999),
                                border: Border.all(color: AppColors.borderHairline),
                              ),
                              child: Text(
                                item.code,
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Badges: Category & Partner
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            item.category,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.primaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.storefront, size: 13, color: AppColors.secondary),
                              const SizedBox(width: 4),
                              Text(
                                item.restaurantName,
                                style: AppTypography.labelSm.copyWith(color: AppColors.secondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Item Name
                    Text(
                      item.name,
                      style: AppTypography.headlineMd.copyWith(
                        fontSize: 22,
                        color: AppColors.textOnSurface,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),

                    // Description
                    Text(
                      'Tentang Menu & Informasi',
                      style: AppTypography.headlineSm.copyWith(
                        color: AppColors.textOnSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.description.isNotEmpty
                          ? item.description
                          : 'Hidangan istimewa racikan mitra UMKM pilihan Dapur Kuliner Depok yang diolah higienis dengan resep otentik.',
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.textSecondaryOnSurface,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Price Container
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderOnSurface),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Harga Satuan',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.textSecondaryOnSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.formattedPrice,
                                style: AppTypography.headlineSm.copyWith(
                                  color: AppColors.textOnSurface,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.verified, size: 14, color: AppColors.secondary),
                                const SizedBox(width: 4),
                                Text(
                                  'Higienis & Halal',
                                  style: AppTypography.labelSm.copyWith(color: AppColors.secondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Action Button
                    PillButton(
                      text: item.isAvailable ? 'Pesan Menu Sekarang' : 'Menu Sedang Habis',
                      leadingIcon: item.isAvailable ? Icons.shopping_bag_outlined : Icons.block,
                      height: 50,
                      onPressed: item.isAvailable
                          ? () {
                              Navigator.pop(context);
                              TopToast.show(
                                this.context,
                                message:
                                    'Menghubungkan ke ${item.restaurantName} untuk ${item.name}...',
                              );
                            }
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userRepo = context.watch<UserRepository>();
    final menuRepo = context.watch<MenuRepository>();
    final profile = userRepo.profile;
    final publishedItems = menuRepo.publishedItems;

    // Filter saved items dynamically based on active favoriteCategories
    final displayItems = publishedItems.where((item) {
      final isSaved = userRepo.isSaved(item.id);
      final matchesPreference = profile.favoriteCategories.isEmpty ||
          profile.favoriteCategories.contains(item.category);
      return isSaved && matchesPreference;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          // Header Bar
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.background.withValues(alpha: 0.92),
            elevation: 0,
            toolbarHeight: 64,
            titleSpacing: 20,
            title: Row(
              children: [
                const DapurKulinerLogo(size: 34),
                const SizedBox(width: 8),
                Text(
                  'DAPUR KULINER',
                  style: AppTypography.headlineSm.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 8),
                Text('|', style: AppTypography.bodySm.copyWith(color: AppColors.borderHairline)),
                const SizedBox(width: 8),
                Text(
                  'Profile',
                  style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.background.withValues(alpha: 0.85),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.help_outline, size: 18, color: AppColors.textSecondary),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  );
                },
              ),
              const SizedBox(width: 12),
            ],
          ),

          // Profile Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),

                  // Profile Identity Card
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) => Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 18 * (1 - value)),
                        child: child,
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.borderHairline),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              // Avatar with gradient ring & badge (tap to edit)
                              GestureDetector(
                                onTap: _showEditProfileModal,
                                child: Stack(
                                  children: [
                                    Container(
                                      width: 68,
                                      height: 68,
                                      padding: const EdgeInsets.all(2.5),
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [
                                            AppColors.primaryContainer,
                                            AppColors.secondary,
                                            AppColors.primary,
                                          ],
                                          begin: Alignment.bottomLeft,
                                          end: Alignment.topRight,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(9999),
                                        child: CustomImage(
                                          imageUrl: profile.avatarPath.isNotEmpty
                                              ? profile.avatarPath
                                              : profile.avatarUrl,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: double.infinity,
                                          fallback: Container(
                                            color: AppColors.surfaceElevated,
                                            child: Center(
                                              child: Text(
                                                profile.initials,
                                                style: AppTypography.headlineMd.copyWith(
                                                  color: AppColors.primaryContainer,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryContainer,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: AppColors.surfaceContainerLow, width: 2),
                                      ),
                                      child: const Center(
                                        child: Icon(Icons.stars, size: 12, color: AppColors.actionLight),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Name & Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          profile.name,
                                          style: AppTypography.headlineLgMobile.copyWith(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textOnSurface,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: _showEditProfileModal,
                                        child: Container(
                                          padding: const EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                            border: Border.all(color: AppColors.borderOnSurface),
                                          ),
                                          child: const Icon(
                                            Icons.edit_outlined,
                                            size: 15,
                                            color: AppColors.secondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    profile.email,
                                    style: AppTypography.bodySm.copyWith(
                                      color: AppColors.textSecondaryOnSurface,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceElevated,
                                          borderRadius: BorderRadius.circular(9999),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.local_fire_department,
                                                size: 13, color: AppColors.secondary),
                                            const SizedBox(width: 4),
                                            Text(
                                              profile.isGuest
                                                  ? 'Mode Tamu Aktif'
                                                  : (profile.isAdmin
                                                      ? 'Administrator UMKM'
                                                      : 'Mahasiswa Polimedia'),
                                              style: AppTypography.labelSm.copyWith(
                                                color: AppColors.secondary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      InkWell(
                                        onTap: _showEditProfileModal,
                                        borderRadius: BorderRadius.circular(9999),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            borderRadius: BorderRadius.circular(9999),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.edit, size: 11, color: AppColors.secondary),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Edit Profil',
                                                style: AppTypography.labelSm.copyWith(
                                                  color: AppColors.secondary,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Dynamic Stats Bar connected to state
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderHairline),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildProfileStat(
                                  userRepo.savedCount.toString(),
                                  'Menu Favorit',
                                ),
                              ),
                              Container(width: 1, height: 28, color: AppColors.borderHairline),
                              Expanded(
                                child: _buildProfileStat(
                                  userRepo.collectionsCount.toString(),
                                  'Kategori Aktif',
                                ),
                              ),
                              Container(width: 1, height: 28, color: AppColors.borderHairline),
                              Expanded(
                                child: _buildProfileStat(
                                  context
                                      .watch<ReviewRepository>()
                                      .getUserReviewCount(profile.email)
                                      .toString(),
                                  'Ulasan Saya',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  ),
                  const SizedBox(height: 28),

                  // Curated Collection & Saved Spots Section (Dynamic Live Feed)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.bookmark, color: AppColors.primaryContainer, size: 20),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Koleksi & Restoran Favorit',
                                style: AppTypography.headlineMd,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          '${displayItems.length} Terpilih',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.primaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Daftar menu tersimpan yang disaring berdasarkan preferensi kategori aktif.',
                    style: AppTypography.bodySm.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 12),

                  // Horizontal Saved Spots Cards from dynamic data
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: menuRepo.isLoading && displayItems.isEmpty
                        ? SizedBox(
                            key: const ValueKey('profile_saved_shimmer'),
                            height: 228,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: 3,
                              separatorBuilder: (_, __) => const SizedBox(width: 16),
                              itemBuilder: (_, __) => const SizedBox(
                                width: 175,
                                child: CategorySkeleton(),
                              ),
                            ),
                          )
                        : displayItems.isEmpty
                            ? Container(
                            key: const ValueKey('empty_saved'),
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.borderHairline),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.bookmark_border, size: 36, color: AppColors.textSecondary),
                                const SizedBox(height: 8),
                                Text('Belum Ada Menu Favorit', style: AppTypography.headlineSm.copyWith(fontSize: 15, color: AppColors.textOnSurface)),
                                const SizedBox(height: 4),
                                Text(
                                  'Aktifkan preferensi kategori di bawah atau simpan menu dari beranda.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodySm.copyWith(fontSize: 11),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            key: ValueKey('saved_${displayItems.length}'),
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: displayItems.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final item = displayItems[index];
                              final isFav = userRepo.isSaved(item.id);

                              return Dismissible(
                                key: ValueKey('fav_${item.id}'),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.redAccent.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                    size: 24,
                                  ),
                                ),
                                onDismissed: (_) {
                                  userRepo.toggleSavedMenu(item.id);
                                  TopToast.show(
                                    context,
                                    message: '${item.name} dihapus dari favorit.',
                                    actionLabel: 'Undo',
                                    onAction: () {
                                      userRepo.toggleSavedMenu(item.id);
                                    },
                                  );
                                },
                                child: _buildDynamicSavedSpotCard(
                                  item: item,
                                  isFavorite: isFav,
                                  onToggleFavorite: () {
                                    userRepo.toggleSavedMenu(item.id);
                                    TopToast.show(
                                      context,
                                      message: isFav
                                          ? '${item.name} dihapus dari favorit.'
                                          : '${item.name} disimpan ke favorit.',
                                    );
                                  },
                                  onTap: () => _showMenuItemDetailModal(item),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 24),

                  // Culinary Discovery Preferences Card
                  Row(
                    children: [
                      const Icon(Icons.room_preferences, color: AppColors.primaryContainer, size: 20),
                      const SizedBox(width: 8),
                      Text('Preferensi Kuliner', style: AppTypography.headlineMd),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Preferred Categories (Directly affects feed)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.restaurant, size: 18, color: AppColors.textSecondaryOnSurface),
                                const SizedBox(width: 6),
                                Text('Kategori Kuliner Favorit', style: AppTypography.headlineSm.copyWith(color: AppColors.textOnSurface)),
                              ],
                            ),
                            Text(
                              '${profile.favoriteCategories.length} Aktif',
                              style: AppTypography.labelSm.copyWith(color: AppColors.textOnSurface),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Memilih kategori akan otomatis memfilter feed menu di halaman ini dan Beranda.',
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondaryOnSurface),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            'Makanan Berat',
                            'Jajanan',
                            'Minuman',
                            'Frozen Food',
                          ].map((cat) {
                            final isSelected = profile.favoriteCategories.contains(cat);
                            return GestureDetector(
                              onTap: () {
                                final updated = List<String>.from(profile.favoriteCategories);
                                if (updated.contains(cat)) {
                                  updated.remove(cat);
                                } else {
                                  updated.add(cat);
                                }
                                userRepo.updateFavoriteCategories(updated);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryContainer
                                      : AppColors.surfaceElevated,
                                  borderRadius: BorderRadius.circular(9999),
                                  border: Border.all(
                                    color: isSelected
                                        ? Colors.transparent
                                        : AppColors.borderHairline,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isSelected) ...[
                                      const Icon(Icons.check, size: 14, color: AppColors.actionLight),
                                      const SizedBox(width: 4),
                                    ],
                                    Text(
                                      cat,
                                      style: AppTypography.labelMd.copyWith(
                                        color: isSelected
                                            ? AppColors.secondary
                                            : AppColors.textSecondaryOnSurface,
                                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 16),

                        // Notification Toggle
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.notifications_active,
                                      size: 20, color: AppColors.textSecondary),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Notifikasi Restoran Baru', style: AppTypography.headlineSm.copyWith(color: AppColors.textOnSurface)),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Kabar pembukaan tempat makan autentik di sekitar',
                                          style: AppTypography.bodySm,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: profile.enableNewRestaurantNotif,
                              activeColor: AppColors.primaryContainer,
                              onChanged: (val) => userRepo.toggleNotification(val),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // App & Account Settings List
                  Row(
                    children: [
                      const Icon(Icons.settings, color: AppColors.primaryContainer, size: 20),
                      const SizedBox(width: 8),
                      Text('Pengaturan & Akun', style: AppTypography.headlineMd),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.surfaceContainerHigh,
                            child: Icon(Icons.badge, size: 20, color: AppColors.textSecondaryOnSurface),
                          ),
                          title: Text('Status Peran Akun', style: AppTypography.headlineSm.copyWith(color: AppColors.textOnSurface)),
                          subtitle: Text(
                            profile.isGuest
                                ? 'Mode Tamu (Ketuk untuk masuk akun)'
                                : (profile.isAdmin
                                    ? 'Administrator UMKM'
                                    : 'Mahasiswa Polimedia'),
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondaryOnSurface),
                          ),
                          trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondaryOnSurface),
                          onTap: () {
                            if (profile.isGuest) {
                              _handleLogout();
                            }
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.surfaceContainerHigh,
                            child: Icon(Icons.location_on, size: 20, color: AppColors.textSecondaryOnSurface),
                          ),
                          title: Text('Pengaturan Lokasi GPS & Privasi', style: AppTypography.headlineSm.copyWith(color: AppColors.textOnSurface)),
                          subtitle: Text('Akurasi tinggi saat aplikasi digunakan', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondaryOnSurface)),
                          trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondaryOnSurface),
                          onTap: () {
                            TopToast.show(
                              context,
                              message: 'GPS aktif: Tanah Baru, Beji, Depok',
                            );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.surfaceContainerHigh,
                            child: Icon(Icons.help_center, size: 20, color: AppColors.textSecondaryOnSurface),
                          ),
                          title: Text('Pusat Bantuan & Tanya Jawab', style: AppTypography.headlineSm.copyWith(color: AppColors.textOnSurface)),
                          subtitle: Text('Panduan kurasi, sistem penilaian resto', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondaryOnSurface)),
                          trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondaryOnSurface),
                          onTap: () {
                            TopToast.show(
                              context,
                              message: 'Membuka pusat bantuan Dapur Kuliner...',
                            );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary,
                            ),
                            child: const Icon(Icons.info, size: 20, color: AppColors.secondary),
                          ),
                          title: Text('Tentang Dapur Kuliner & Visi Misi', style: AppTypography.headlineSm.copyWith(color: AppColors.textOnSurface)),
                          subtitle: Text('Informasi UMKM, latar belakang, dan visi misi', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondaryOnSurface)),
                          trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondaryOnSurface),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const AboutScreen()),
                            );
                          },
                        ),
                        const Divider(height: 1),

                        // Paspor Kurator Badge
                        Container(
                          margin: const EdgeInsets.all(14),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.surfaceElevated, AppColors.surfaceContainer],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderHairline),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.secondaryContainer.withValues(alpha: 0.2),
                                ),
                                child: const Icon(Icons.verified, size: 22, color: AppColors.secondary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Paspor Kurator Kuliner',
                                      style: AppTypography.labelLg.copyWith(
                                        color: AppColors.textOnSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Kunjungi 2 restoran baru lagi untuk membuka lencana Omakase Master.',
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

                  // Logout Action
                  Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                      ),
                      icon: _isLoggingOut
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.error),
                            )
                          : const Icon(Icons.logout, size: 20),
                      label: Text(
                        _isLoggingOut ? 'Memproses Keluar...' : 'Keluar Akun',
                        style: AppTypography.labelLg.copyWith(color: AppColors.error),
                      ),
                      onPressed: _isLoggingOut ? null : _handleLogout,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'DAPUR KULINER • Platform Promosi Digital UMKM Kuliner Lokal',
                      style: AppTypography.labelSm.copyWith(fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStat(String value, String label) {
    final targetCount = int.tryParse(value) ?? 0;
    return Column(
      children: [
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: targetCount),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, animatedValue, _) => Text(
            '$animatedValue',
            style: AppTypography.headlineMd.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textOnSurface,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.labelSm.copyWith(
            fontSize: 11,
            color: AppColors.textSecondaryOnSurface,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDynamicSavedSpotCard({
    required MenuItem item,
    required bool isFavorite,
    required VoidCallback onToggleFavorite,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderHairline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Hero(
                tag: 'profile_menu_${item.id}',
                child: CustomImage(
                  imageUrl: item.imageUrl,
                  height: 76,
                  width: 76,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          item.category,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.secondary,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item.code,
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 10,
                          color: AppColors.textSecondaryOnSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.name,
                    style: AppTypography.headlineSm.copyWith(
                      fontSize: 14,
                      color: AppColors.textOnSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.storefront, size: 12, color: AppColors.textSecondaryOnSurface),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.restaurantName,
                          style: AppTypography.bodySm.copyWith(
                            fontSize: 11,
                            color: AppColors.textSecondaryOnSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.formattedPrice,
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.textOnSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onToggleFavorite,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isFavorite
                      ? AppColors.primary
                      : AppColors.surfaceElevated,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isFavorite ? Icons.bookmark : Icons.bookmark_outline,
                  size: 18,
                  color: isFavorite ? AppColors.secondary : AppColors.textSecondaryOnSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
