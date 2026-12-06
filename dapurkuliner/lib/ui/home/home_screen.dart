import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/custom_image.dart';
import '../../core/widgets/dapur_kuliner_logo.dart';
import '../../core/widgets/interactive_scale.dart';
import '../../core/widgets/live_pulse_dot.dart';
import '../../core/widgets/shimmer_skeleton.dart';
import '../../data/models/menu_item.dart';
import '../../data/repositories/menu_repository.dart';
import '../../data/repositories/review_repository.dart';
import '../../data/repositories/user_repository.dart';
import 'widgets/menu_reviews_modal.dart';
import 'widgets/random_menu_wheel_modal.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _searchHints = [
    'Cari nasi goreng, ayam geprek...',
    'Cari minuman segar sekitar Polimedia...',
    'Cari jajanan hemat mahasiswa...',
  ];

  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  int _hintIndex = 0;
  Timer? _hintTimer;

  @override
  void initState() {
    super.initState();
    _hintTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || _searchQuery.isNotEmpty) return;
      setState(() {
        _hintIndex = (_hintIndex + 1) % _searchHints.length;
      });
    });
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> _filterCategories = [
    {'name': 'Semua', 'icon': Icons.restaurant_menu},
    {'name': 'Makanan Berat', 'icon': Icons.lunch_dining},
    {'name': 'Jajanan', 'icon': Icons.bakery_dining},
    {'name': 'Minuman', 'icon': Icons.local_cafe},
    {'name': 'Frozen Food', 'icon': Icons.ac_unit},
  ];

  void _showMenuItemDetailModal(MenuItem item) {
    showMenuReviewsModal(context, item);
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic centralized data from MenuRepository
    final menuRepo = context.watch<MenuRepository>();
    final publishedItems = menuRepo.publishedItems;

    // Filter menu items based on selected category and search query
    final query = _searchQuery.trim().toLowerCase();
    final displayItems = publishedItems.where((item) {
      final matchesCategory = _selectedCategory == 'Semua' ||
          item.category.toLowerCase().contains(_selectedCategory.toLowerCase());
      final matchesQuery = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.restaurantName.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.secondary,
          backgroundColor: AppColors.primary,
          onRefresh: () async {
            final reviewRepo = context.read<ReviewRepository>();
            await Future.wait([
              menuRepo.loadMenus(),
              reviewRepo.loadReviews(),
            ]);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
            // App Bar with Logo & Location (collapses/floats smoothly on scroll)
            SliverAppBar(
              primary: false,
              pinned: false,
              floating: true,
              snap: true,
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              toolbarHeight: 64,
              titleSpacing: 20,
            title: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const DapurKulinerLogo(size: 34),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'DAPUR KULINER',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 9,
                          letterSpacing: 0.8,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            'Depok, Jawa Barat',
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.textSecondary),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const LivePulseDot(color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text(
                      'Live',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.background.withValues(alpha: 0.85),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.search, size: 20, color: AppColors.textPrimary),
                ),
                onPressed: () {
                  if (widget.onNavigateTab != null) {
                    widget.onNavigateTab!(1); // Go to categories tab
                  }
                },
              ),
              const SizedBox(width: 12),
            ],
          ),

          // Collapsing Greeting Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'DAPUR KULINER DEPOK',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.primaryContainer,
                              letterSpacing: 0.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(9999),
                          border: Border.all(color: AppColors.borderHairline),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.bolt, size: 14, color: AppColors.textOnSurface),
                            const SizedBox(width: 4),
                            Text(
                              'Siap Antar Hangat',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.textOnSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bingung Mau Makan Apa?',
                    style: AppTypography.headlineLgMobile.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pilihan menu terverifikasi langsung dari mitra UMKM kuliner.',
                    style: AppTypography.bodySm.copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
          ),

          // Pinned Search Bar & Category Filter
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickySearchAndFilterDelegate(
              searchController: _searchController,
              searchQuery: _searchQuery,
              hintText: _searchHints[_hintIndex],
              onSearchChanged: (value) => setState(() => _searchQuery = value),
              onClearSearch: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
              categories: _filterCategories,
              selectedCategory: _selectedCategory,
              onSelectCategory: (name) => setState(() => _selectedCategory = name),
            ),
          ),

          // Body Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  InteractiveScale(
                    onTap: () => showRandomMenuWheelModal(context),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderOnSurface),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.casino_outlined,
                              color: AppColors.secondary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bingung Mau Makan Apa?',
                                  style: AppTypography.headlineSm.copyWith(
                                    fontSize: 14,
                                    color: AppColors.textOnSurface,
                                  ),
                                ),
                                Text(
                                  'Putar roda pilihan acak menu UMKM Depok',
                                  style: AppTypography.bodySm.copyWith(
                                    fontSize: 11,
                                    color: AppColors.textSecondaryOnSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: AppColors.textOnSurface,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Featured Promo Banner
                  Container(
                    width: double.infinity,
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.storefront, size: 14, color: AppColors.secondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    'DAPUR KULINER DEPOK',
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.secondary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.schedule, size: 14, color: AppColors.textSecondaryOnSurface),
                                const SizedBox(width: 4),
                                Text(
                                  'Buka Tiap Hari',
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.textSecondaryOnSurface,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Aneka Kuliner UMKM Terpilih',
                                    style: AppTypography.headlineMd.copyWith(
                                      color: AppColors.textOnSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Pesan langsung hidangan favoritmu cepat, lezat & higienis.',
                                    style: AppTypography.bodyMd.copyWith(
                                      color: AppColors.textSecondaryOnSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryContainer,
                                foregroundColor: AppColors.actionLight,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                elevation: 4,
                              ),
                              onPressed: () {
                                if (widget.onNavigateTab != null) {
                                  widget.onNavigateTab!(1);
                                }
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Kategori', style: AppTypography.labelMd.copyWith(color: AppColors.secondary)),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.restaurant_menu, size: 16),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Section Title: Menu & Resto Pilihan (Synchronized Live with MenuRepository)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Menu & Resto Pilihan',
                                style: AppTypography.headlineMd,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(9999),
                                border: Border.all(
                                  color: AppColors.primaryContainer.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.local_fire_department,
                                      size: 13, color: AppColors.primaryContainer),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${displayItems.length} Menu',
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.primaryContainer,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          if (widget.onNavigateTab != null) {
                            widget.onNavigateTab!(1);
                          }
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Lihat Semua',
                              style: AppTypography.labelSm.copyWith(color: AppColors.textPrimary),
                            ),
                            const Icon(Icons.chevron_right, size: 16, color: AppColors.textSecondary),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Katalog menu lezat yang tersinkronisasi otomatis dengan Admin Portal',
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 14),

                  // Shimmer / Empty / Menu List
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: menuRepo.isLoading && displayItems.isEmpty
                        ? const Column(
                            key: ValueKey('home_shimmer'),
                            children: [
                              MenuCardSkeleton(),
                              SizedBox(height: 16),
                              MenuCardSkeleton(),
                              SizedBox(height: 16),
                              MenuCardSkeleton(),
                            ],
                          )
                        : displayItems.isEmpty
                            ? Container(
                            key: const ValueKey('home_empty'),
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.borderOnSurface),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceElevated,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.borderOnSurface),
                                  ),
                                  child: const Icon(
                                    Icons.lunch_dining_outlined,
                                    size: 28,
                                    color: AppColors.textOnSurface,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Belum Ada Menu di Kategori Ini',
                                  style: AppTypography.headlineSm.copyWith(
                                    fontSize: 16,
                                    color: AppColors.textOnSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Menu yang ditambahkan atau diterbitkan di Admin Portal akan otomatis tampil di sini.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodySm.copyWith(
                                    fontSize: 12,
                                    color: AppColors.textSecondaryOnSurface,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryContainer,
                                    foregroundColor: AppColors.actionLight,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                                  ),
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text('Tampilkan Semua Kategori'),
                                  onPressed: () {
                                    setState(() {
                                      _selectedCategory = 'Semua';
                                    });
                                  },
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            key: ValueKey('home_${_selectedCategory}_${displayItems.length}'),
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: displayItems.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              final item = displayItems[index];
                              final userRepo = context.watch<UserRepository>();
                              final reviewRepo = context.watch<ReviewRepository>();
                              final isSaved = userRepo.isSaved(item.id);
                              final avgRating = reviewRepo.getAverageRating(item.id);
                              final reviewCount = reviewRepo.getReviewsForMenu(item.id).length;
                              return TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.0, end: 1.0),
                                duration: Duration(milliseconds: 260 + (index * 55).clamp(0, 275)),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, child) => Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 16 * (1 - value)),
                                    child: child,
                                  ),
                                ),
                                child: InteractiveScale(
                                  onTap: () => _showMenuItemDetailModal(item),
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: AppColors.borderOnSurface),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.25),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Top Image with badges
                                        Stack(
                                          children: [
                                            Hero(
                                              tag: 'home_menu_${item.id}',
                                              child: CustomImage(
                                                imageUrl: item.imageUrl,
                                                height: 176,
                                                width: double.infinity,
                                                borderRadius: BorderRadius.circular(16),
                                              ),
                                            ),
                                            // Gradient overlay
                                            Positioned.fill(
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(16),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      begin: Alignment.topCenter,
                                                      end: Alignment.bottomCenter,
                                                      colors: [
                                                        Colors.black.withValues(alpha: 0.35),
                                                        Colors.transparent,
                                                        AppColors.surfaceContainer.withValues(alpha: 0.8),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            // Code & Category badge (Top Left)
                                            Positioned(
                                              top: 10,
                                              left: 10,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: AppColors.surface.withValues(alpha: 0.94),
                                                  borderRadius: BorderRadius.circular(9999),
                                                  border: Border.all(color: AppColors.borderOnSurface),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    const Icon(Icons.tag, size: 14, color: AppColors.textOnSurface),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      '${item.code} • ${item.category}',
                                                      style: AppTypography.labelSm.copyWith(color: AppColors.textOnSurface),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            // Availability status badge (Top Right)
                                            Positioned(
                                              top: 10,
                                              right: 10,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: item.isAvailable
                                                      ? AppColors.surfaceElevated.withValues(alpha: 0.9)
                                                      : AppColors.errorContainer.withValues(alpha: 0.85),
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
                                            // Bottom tag: Mitra UMKM
                                            Positioned(
                                              bottom: 10,
                                              left: 10,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryContainer,
                                                  borderRadius: BorderRadius.circular(9999),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    const Icon(Icons.storefront, size: 13, color: AppColors.actionLight),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      item.restaurantName,
                                                      style: AppTypography.labelSm.copyWith(
                                                        color: AppColors.actionLight,
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            // Interactive Bookmark button (Bottom Right)
                                            Positioned(
                                              bottom: 10,
                                              right: 10,
                                              child: GestureDetector(
                                                onTap: () {
                                                  HapticFeedback.lightImpact();
                                                  userRepo.toggleSavedMenu(item.id);
                                                },
                                                child: AnimatedContainer(
                                                  duration: const Duration(milliseconds: 220),
                                                  curve: Curves.easeOutCubic,
                                                  width: 36,
                                                  height: 36,
                                                  decoration: BoxDecoration(
                                                    color: isSaved
                                                        ? AppColors.primaryContainer
                                                        : AppColors.surfaceBase.withValues(alpha: 0.88),
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                      color: isSaved
                                                          ? Colors.transparent
                                                          : AppColors.borderHairline,
                                                    ),
                                                  ),
                                                  child: AnimatedSwitcher(
                                                    duration: const Duration(milliseconds: 240),
                                                    transitionBuilder: (child, anim) => ScaleTransition(
                                                      scale: CurvedAnimation(
                                                        parent: anim,
                                                        curve: Curves.easeOutBack,
                                                      ),
                                                      child: child,
                                                    ),
                                                    child: Icon(
                                                      isSaved ? Icons.bookmark : Icons.bookmark_outline,
                                                      key: ValueKey<bool>(isSaved),
                                                      size: 18,
                                                      color: isSaved
                                                          ? AppColors.actionLight
                                                          : AppColors.textPrimary,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),

                                        // Title, Description & Action Button
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.name,
                                                    style: AppTypography.headlineMd.copyWith(
                                                      color: AppColors.textOnSurface,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    item.description.isNotEmpty
                                                        ? item.description
                                                        : 'Menu lezat pilihan khas UMKM ${item.restaurantName}',
                                                    style: AppTypography.bodyMd.copyWith(
                                                      color: AppColors.textSecondaryOnSurface,
                                                      height: 1.5,
                                                    ),
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            // Circle action button
                                            Container(
                                              width: 44,
                                              height: 44,
                                              decoration: const BoxDecoration(
                                                color: AppColors.primary,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Center(
                                                child: Icon(
                                                  Icons.north_east,
                                                  size: 20,
                                                  color: AppColors.secondary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),

                                        // Bottom info pill (Price & Order CTA)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceElevated.withValues(alpha: 0.5),
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(color: AppColors.borderHairline),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    const Icon(Icons.sell, size: 16, color: AppColors.tertiary),
                                                    const SizedBox(width: 6),
                                                    Flexible(
                                                      child: Text(
                                                        item.formattedPrice,
                                                        style: AppTypography.labelLg.copyWith(
                                                          color: AppColors.textOnSurface,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: AppColors.surfaceContainer,
                                                  borderRadius: BorderRadius.circular(9999),
                                                  border: Border.all(color: AppColors.borderHairline),
                                                ),
                                                child: Text(
                                                  '⭐ ${avgRating.toStringAsFixed(1)} ($reviewCount)',
                                                  style: AppTypography.labelSm.copyWith(
                                                    color: AppColors.tertiary,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
      ),
    );
  }
}

class _StickySearchAndFilterDelegate extends SliverPersistentHeaderDelegate {
  final TextEditingController searchController;
  final String searchQuery;
  final String hintText;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final List<Map<String, dynamic>> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelectCategory;

  _StickySearchAndFilterDelegate({
    required this.searchController,
    required this.searchQuery,
    required this.hintText,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.categories,
    required this.selectedCategory,
    required this.onSelectCategory,
  });

  @override
  double get minExtent => 122;

  @override
  double get maxExtent => 122;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final isPinned = shrinkOffset > 0 || overlapsContent;
    return Container(
      decoration: BoxDecoration(
        color: isPinned
            ? AppColors.background.withValues(alpha: 0.95)
            : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: isPinned ? AppColors.border : Colors.transparent,
          ),
        ),
        boxShadow: isPinned
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
      child: Column(
        children: [
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderOnSurface),
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                if (searchQuery.isEmpty)
                  IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 44, right: 16),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.25),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: Align(
                          key: ValueKey(hintText),
                          alignment: Alignment.centerLeft,
                          child: Text(
                            hintText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.textSecondaryOnSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                TextField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  style: AppTypography.bodySm.copyWith(
                    fontSize: 13,
                    color: AppColors.textOnSurface,
                  ),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    filled: false,
                    prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textSecondaryOnSurface),
                    prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, size: 16, color: AppColors.textSecondaryOnSurface),
                            onPressed: onClearSearch,
                          )
                        : null,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final isSelected = selectedCategory == cat['name'];
                return GestureDetector(
                  onTap: () => onSelectCategory(cat['name'] as String),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.background.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          cat['icon'] as IconData,
                          size: 16,
                          color: isSelected ? AppColors.secondary : AppColors.accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          cat['name'] as String,
                          style: AppTypography.labelMd.copyWith(
                            fontSize: 12,
                            color: isSelected ? AppColors.secondary : AppColors.textSecondary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickySearchAndFilterDelegate oldDelegate) {
    return oldDelegate.selectedCategory != selectedCategory ||
        oldDelegate.searchQuery != searchQuery ||
        oldDelegate.hintText != hintText;
  }
}
