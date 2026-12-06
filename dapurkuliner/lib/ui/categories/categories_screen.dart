import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/custom_image.dart';
import '../../core/widgets/dapur_kuliner_logo.dart';
import '../../core/widgets/interactive_scale.dart';
import '../../core/widgets/shimmer_skeleton.dart';
import '../../data/models/menu_item.dart';
import '../../data/repositories/menu_repository.dart';
import '../../data/repositories/review_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../home/widgets/menu_reviews_modal.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMenuItemDetailModal(MenuItem item) {
    showMenuReviewsModal(context, item);
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic centralized data from MenuRepository
    final menuRepo = context.watch<MenuRepository>();
    final publishedItems = menuRepo.publishedItems;

    // Define 4 core categories dynamically connected to MenuRepository
    final categoriesData = [
      {
        'id': 'makanan_berat',
        'title': 'Makanan Berat',
        'icon': Icons.dinner_dining,
      },
      {
        'id': 'jajanan',
        'title': 'Jajanan',
        'icon': Icons.bakery_dining,
      },
      {
        'id': 'minuman',
        'title': 'Minuman',
        'icon': Icons.local_cafe,
      },
      {
        'id': 'frozen',
        'title': 'Frozen Food',
        'icon': Icons.ac_unit,
      },
    ];

    // Filter categories based on search query
    final filteredCategories = categoriesData.where((cat) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      final title = cat['title'] as String;
      final featured = menuRepo.getFeaturedItemName(title).toLowerCase();
      return title.toLowerCase().contains(q) || featured.contains(q);
    }).toList();

    // Filter menu items dynamically from MenuRepository
    final filteredMenuItems = publishedItems.where((item) {
      final matchesQuery = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.restaurantName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.code.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesPill = _selectedFilter == 'all' ||
          (_selectedFilter == 'makanan_berat' &&
              item.category.toLowerCase().contains('berat')) ||
          (_selectedFilter == 'jajanan' &&
              item.category.toLowerCase().contains('jajan')) ||
          (_selectedFilter == 'minuman' &&
              item.category.toLowerCase().contains('minum')) ||
          (_selectedFilter == 'frozen' &&
              item.category.toLowerCase().contains('froz'));

      return matchesQuery && matchesPill;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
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
          // Fixed Header
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.background.withValues(alpha: 0.92),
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
          ),

          // Search & Filter header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryContainer,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'DAPUR KULINER UMKM',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.primaryContainer,
                          letterSpacing: 1.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kategori Kuliner & Menu UMKM',
                    style: AppTypography.headlineLgMobile.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Jelajahi Berdasarkan Kategori untuk menemukan menu favorit UMKM Tanah Baru & Beji',
                    style: AppTypography.bodySm.copyWith(height: 1.4),
                  ),
                  const SizedBox(height: 24),

                  // Search Bar
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.borderOnSurface),
                    ),
                    child: Row(
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 16, right: 10),
                          child: Icon(Icons.search, color: AppColors.textSecondaryOnSurface, size: 20),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            style: AppTypography.bodySm.copyWith(
                              fontSize: 13,
                              color: AppColors.textOnSurface,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Cari makanan berat, jajanan, minuman, frozen...',
                              hintStyle: AppTypography.bodySm.copyWith(color: AppColors.textSecondaryOnSurface),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val.trim();
                              });
                            },
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.cancel, color: AppColors.textSecondary, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Filter Pills
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildFilterPill('all', 'Semua Kategori (${publishedItems.length})', Icons.restaurant),
                        const SizedBox(width: 8),
                        _buildFilterPill('makanan_berat', 'Makanan Berat', Icons.dinner_dining),
                        const SizedBox(width: 8),
                        _buildFilterPill('jajanan', 'Jajanan', Icons.bakery_dining),
                        const SizedBox(width: 8),
                        _buildFilterPill('minuman', 'Minuman', Icons.local_cafe),
                        const SizedBox(width: 8),
                        _buildFilterPill('frozen', 'Frozen Food', Icons.ac_unit),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Kategori Unggulan Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Kategori Unggulan',
                                style: AppTypography.headlineSm,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              child: Text(
                                '${categoriesData.length} Khas',
                                style: AppTypography.labelSm.copyWith(color: AppColors.primaryContainer),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('Harga Terendah Real-Time', style: AppTypography.labelSm),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 2-Column Dynamic Category Cards Grid
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: menuRepo.isLoading && menuRepo.publishedItems.isEmpty
                        ? GridView.builder(
                            key: const ValueKey('cat_grid_shimmer'),
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.72,
                            ),
                            itemCount: 4,
                            itemBuilder: (_, __) => const CategorySkeleton(),
                          )
                        : GridView.builder(
                            key: ValueKey('cat_grid_${filteredCategories.length}'),
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.72,
                            ),
                            itemCount: filteredCategories.length,
                    itemBuilder: (context, index) {
                      final cat = filteredCategories[index];
                      final catTitle = cat['title'] as String;
                      final catId = cat['id'] as String;
                      final startingPrice = menuRepo.getFormattedStartingPrice(catTitle);
                      final featuredName = menuRepo.getFeaturedItemName(catTitle);
                      final imageUrl = menuRepo.getCategoryImage(catTitle);
                      final activeCount = menuRepo.getActiveCountForCategory(catTitle);

                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: Duration(milliseconds: 260 + (index * 60).clamp(0, 240)),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) => Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 14 * (1 - value)),
                            child: child,
                          ),
                        ),
                        child: _buildDynamicCategoryCard(
                          id: catId,
                          title: catTitle,
                          startingPrice: startingPrice,
                          featuredItem: featuredName,
                          imageUrl: imageUrl,
                          activeCount: activeCount,
                        ),
                      );
                    },
                          ),
                  ),
                  const SizedBox(height: 28),

                  // Direktori Restoran & Menu Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Direktori Menu & Restoran UMKM', style: AppTypography.headlineMd),
                            const SizedBox(height: 2),
                            Text(
                              'Menampilkan ${filteredMenuItems.length} menu aktif dari MenuRepository',
                              style: AppTypography.bodySm,
                            ),
                          ],
                        ),
                      ),
                      if (_selectedFilter != 'all' || _searchQuery.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _selectedFilter = 'all';
                              _searchQuery = '';
                              _searchController.clear();
                            });
                          },
                          child: Text(
                            'Reset Filter',
                            style: AppTypography.labelSm.copyWith(color: AppColors.primaryContainer),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Dynamic Menu List from MenuRepository
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: menuRepo.isLoading && filteredMenuItems.isEmpty
                        ? const Column(
                            key: ValueKey('cat_list_shimmer'),
                            children: [
                              MenuCardSkeleton(),
                              SizedBox(height: 16),
                              MenuCardSkeleton(),
                            ],
                          )
                        : filteredMenuItems.isEmpty
                            ? Container(
                            key: const ValueKey('cat_empty'),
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
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceElevated,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.borderOnSurface),
                                  ),
                                  child: const Icon(
                                    Icons.search_off,
                                    size: 26,
                                    color: AppColors.textSecondaryOnSurface,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Tidak ada menu yang sesuai',
                                  style: AppTypography.headlineSm.copyWith(
                                    fontSize: 16,
                                    color: AppColors.textOnSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Coba ubah kata kunci pencarian atau pilih kategori lain.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodySm.copyWith(
                                    fontSize: 12,
                                    color: AppColors.textSecondaryOnSurface,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryContainer,
                                    foregroundColor: AppColors.actionLight,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _selectedFilter = 'all';
                                      _searchQuery = '';
                                      _searchController.clear();
                                    });
                                  },
                                  child: const Text('Tampilkan Semua Menu'),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            key: ValueKey('cat_${_selectedFilter}_${_searchQuery}_${filteredMenuItems.length}'),
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filteredMenuItems.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              final item = filteredMenuItems[index];
                              return TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.0, end: 1.0),
                                duration: Duration(milliseconds: 260 + (index * 55).clamp(0, 275)),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, child) => Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 14 * (1 - value)),
                                    child: child,
                                  ),
                                ),
                                child: _buildDynamicMenuItemCard(item),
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
    );
  }

  Widget _buildFilterPill(String id, String label, IconData icon) {
    final isSelected = _selectedFilter == id;
    return InteractiveScale(
      onTap: () => setState(() => _selectedFilter = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.background.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.border,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryContainer.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppColors.actionLight : AppColors.secondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.labelMd.copyWith(
                color: isSelected ? AppColors.actionLight : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicCategoryCard({
    required String id,
    required String title,
    required String startingPrice,
    required String featuredItem,
    required String imageUrl,
    required int activeCount,
  }) {
    final isFiltered = _selectedFilter == id;

    return InteractiveScale(
      onTap: () => setState(() => _selectedFilter = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isFiltered ? AppColors.primaryContainer : AppColors.borderHairline,
            width: isFiltered ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with dynamic item count badge
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  CustomImage(
                    // PERBAIKAN: Jika activeCount 0, set imageUrl menjadi string kosong '' untuk memunculkan placeholder.
                    imageUrl: activeCount > 0 ? imageUrl : '',
                    height: 110,
                    width: double.infinity,
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceBase.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.restaurant, color: AppColors.secondary, size: 12),
                          const SizedBox(width: 4),
                          Text(
                            '$activeCount Menu',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Title & Featured
            Text(
              title,
              style: AppTypography.headlineSm.copyWith(
                color: AppColors.textOnSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              featuredItem,
              style: AppTypography.bodySm.copyWith(
                fontSize: 11,
                color: AppColors.textSecondaryOnSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),

            // Dynamic Starting Price & Arrow Button
            Container(
              padding: const EdgeInsets.only(top: 8),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.borderOnSurface)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MULAI',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 9,
                          color: AppColors.textSecondaryOnSurface,
                        ),
                      ),
                      Text(
                        startingPrice,
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.textOnSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.arrow_forward,
                        color: AppColors.secondary,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicMenuItemCard(MenuItem item) {
    final userRepo = context.watch<UserRepository>();
    final reviewRepo = context.watch<ReviewRepository>();
    final isSaved = userRepo.isSaved(item.id);
    final avgRating = reviewRepo.getAverageRating(item.id);
    final reviewCount = reviewRepo.getReviewsForMenu(item.id).length;

    return InteractiveScale(
      onTap: () => _showMenuItemDetailModal(item),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.borderHairline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image with code badge
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      Hero(
                        tag: 'cat_menu_${item.id}',
                        child: CustomImage(
                          imageUrl: item.imageUrl,
                          width: 95,
                          height: 95,
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        left: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLowest.withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.code,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.textPrimary,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),

                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(9999),
                              border: Border.all(color: AppColors.borderOnSurface),
                            ),
                            child: Text(
                              item.category,
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.textOnSurface,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: item.isAvailable
                                      ? AppColors.successContainer.withValues(alpha: 0.4)
                                      : AppColors.errorContainer.withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: item.isAvailable ? AppColors.success : AppColors.error,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      item.isAvailable ? 'Tersedia' : 'Habis',
                                      style: AppTypography.labelSm.copyWith(
                                        color: item.isAvailable ? AppColors.success : AppColors.error,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  userRepo.toggleSavedMenu(item.id);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: isSaved
                                        ? AppColors.primary
                                        : AppColors.surfaceElevated,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSaved
                                          ? AppColors.secondary
                                          : AppColors.borderOnSurface,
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
                                      size: 16,
                                      color: isSaved
                                          ? AppColors.secondary
                                          : AppColors.textSecondaryOnSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.name,
                        style: AppTypography.headlineSm.copyWith(
                          fontSize: 15,
                          color: AppColors.textOnSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.storefront, size: 14, color: AppColors.textSecondaryOnSurface),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.restaurantName,
                              style: AppTypography.bodySm.copyWith(
                                fontSize: 12,
                                color: AppColors.textSecondaryOnSurface,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.formattedPrice,
                              style: AppTypography.headlineSm.copyWith(
                                color: AppColors.textOnSurface,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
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
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Divider and Action Bar
            Container(
              padding: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.borderHairline)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.description.isNotEmpty
                          ? item.description
                          : 'Menu rekomendasi khas UMKM ${item.restaurantName}',
                      style: AppTypography.bodySm.copyWith(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryContainer,
                      foregroundColor: AppColors.actionLight,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    ),
                    onPressed: () => _showMenuItemDetailModal(item),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Pesan',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.actionLight,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward, size: 12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}