import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/custom_image.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/brand_logo.dart';
import '../../data/models/menu_item.dart';
import '../../data/repositories/menu_repository.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'Semua';

  final List<Map<String, dynamic>> _filterCategories = [
    {'name': 'Semua', 'icon': Icons.restaurant_menu},
    {'name': 'Makanan Berat', 'icon': Icons.lunch_dining},
    {'name': 'Jajanan', 'icon': Icons.bakery_dining},
    {'name': 'Minuman', 'icon': Icons.local_cafe},
    {'name': 'Frozen Food', 'icon': Icons.ac_unit},
  ];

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
                          CustomImage(
                            imageUrl: item.imageUrl,
                            height: 220,
                            width: double.infinity,
                          ),
                          // Availability badge (Top Right)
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
                          // Code Badge (Top Left)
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
                      style: AppTypography.headlineMd.copyWith(fontSize: 22),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),

                    // Description
                    Text('Tentang Menu & Kelezatan', style: AppTypography.headlineSm),
                    const SizedBox(height: 6),
                    Text(
                      item.description.isNotEmpty
                          ? item.description
                          : 'Hidangan istimewa racikan mitra UMKM pilihan Dapur Kuliner Depok yang diolah higienis dengan resep otentik.',
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary, height: 1.5),
                    ),
                    const SizedBox(height: 18),

                    // Price info container
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Harga Satuan', style: AppTypography.labelSm),
                              const SizedBox(height: 2),
                              Text(
                                item.formattedPrice,
                                style: AppTypography.headlineSm.copyWith(
                                  color: AppColors.primaryContainer,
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
                              border: Border.all(color: AppColors.borderHairline),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.verified, size: 14, color: AppColors.secondary),
                                const SizedBox(width: 4),
                                Text(
                                  'Higienis & Segar',
                                  style: AppTypography.labelSm.copyWith(color: AppColors.secondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Action button
                    PillButton(
                      text: item.isAvailable ? 'Pesan Menu Sekarang' : 'Menu Sedang Habis',
                      leadingIcon: item.isAvailable ? Icons.shopping_bag_outlined : Icons.block,
                      height: 50,
                      onPressed: item.isAvailable
                          ? () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: AppColors.surfaceElevated,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9999),
                                  ),
                                  content: Text(
                                    'Menghubungkan ke ${item.restaurantName} untuk ${item.name}...',
                                    style: AppTypography.bodySm,
                                  ),
                                ),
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
    // Dynamic centralized data from MenuRepository
    final menuRepo = context.watch<MenuRepository>();
    final publishedItems = menuRepo.publishedItems;

    // Filter menu items based on selected category
    final displayItems = publishedItems.where((item) {
      if (_selectedCategory == 'Semua') return true;
      return item.category.toLowerCase().contains(_selectedCategory.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceBase,
      body: CustomScrollView(
        slivers: [
          // App Bar with Logo & Location
          SliverAppBar(
            pinned: true,
            floating: true,
            backgroundColor: AppColors.surfaceBase.withValues(alpha: 0.9),
            elevation: 0,
            toolbarHeight: 64,
            titleSpacing: 20,
            title: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(color: AppColors.borderHairline),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandLogo(size: 26),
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
              IconButton(
                icon: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderHairline),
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

          // Body Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),

                  // Greeting Section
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
                            const Icon(Icons.bolt, size: 14, color: AppColors.secondary),
                            const SizedBox(width: 4),
                            Text(
                              'Siap Antar Hangat',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.textPrimary,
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
                  const SizedBox(height: 4),
                  Text(
                    'Pilihan menu terverifikasi langsung dari mitra UMKM kuliner.',
                    style: AppTypography.bodySm,
                  ),
                  const SizedBox(height: 18),

                  // Quick Filter Pills (Horizontal Scroll)
                  Text(
                    'Jelajahi Berdasarkan Kategori',
                    style: AppTypography.labelMd.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filterCategories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final cat = _filterCategories[index];
                        final isSelected = _selectedCategory == cat['name'];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedCategory = cat['name'] as String;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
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
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primaryContainer.withValues(alpha: 0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  cat['icon'] as IconData,
                                  size: 18,
                                  color: isSelected
                                      ? AppColors.actionLight
                                      : AppColors.secondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  cat['name'] as String,
                                  style: AppTypography.labelMd.copyWith(
                                    color: isSelected
                                        ? AppColors.actionLight
                                        : AppColors.textSecondary,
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
                  const SizedBox(height: 18),

                  // Featured Promo Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.surfaceElevated,
                          AppColors.surfaceContainer,
                          AppColors.surfaceBase,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderHairline),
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
                                color: AppColors.primaryContainer.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.storefront, size: 14, color: AppColors.primaryContainer),
                                  const SizedBox(width: 4),
                                  Text(
                                    'DAPUR KULINER DEPOK',
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.primaryContainer,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.schedule, size: 14, color: AppColors.secondary),
                                const SizedBox(width: 4),
                                Text('Buka Tiap Hari', style: AppTypography.labelSm),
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
                                    style: AppTypography.headlineMd,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Pesan langsung hidangan favoritmu cepat, lezat & higienis.',
                                    style: AppTypography.bodySm,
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
                                  Text('Kategori', style: AppTypography.labelMd.copyWith(color: Colors.white)),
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
                  const SizedBox(height: 24),

                  // Section Title: Menu & Resto Pilihan (Synchronized Live with MenuRepository)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text('Menu & Resto Pilihan', style: AppTypography.headlineMd),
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

                  // Empty State if no items in category
                  if (displayItems.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.borderHairline),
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
                              border: Border.all(color: AppColors.borderHairline),
                            ),
                            child: const Icon(
                              Icons.lunch_dining_outlined,
                              size: 28,
                              color: AppColors.primaryContainer,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Belum Ada Menu di Kategori Ini',
                            style: AppTypography.headlineSm.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Menu yang ditambahkan atau diterbitkan di Admin Portal akan otomatis tampil di sini.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySm.copyWith(fontSize: 12),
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
                  else
                    // Dynamic Menu List Cards from MenuRepository
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: displayItems.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final item = displayItems[index];
                        return GestureDetector(
                          onTap: () => _showMenuItemDetailModal(item),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.borderHairline),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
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
                                    CustomImage(
                                      imageUrl: item.imageUrl,
                                      height: 176,
                                      width: double.infinity,
                                      borderRadius: BorderRadius.circular(16),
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
                                          color: AppColors.surfaceElevated.withValues(alpha: 0.9),
                                          borderRadius: BorderRadius.circular(9999),
                                          border: Border.all(color: AppColors.borderHairline),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.tag, size: 14, color: AppColors.primaryContainer),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${item.code} • ${item.category}',
                                              style: AppTypography.labelSm.copyWith(color: AppColors.textPrimary),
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
                                            style: AppTypography.headlineMd,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item.description.isNotEmpty
                                                ? item.description
                                                : 'Menu lezat pilihan khas UMKM ${item.restaurantName}',
                                            style: AppTypography.bodySm,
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
                                        color: AppColors.actionLight,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.north_east,
                                          size: 20,
                                          color: AppColors.surfaceBase,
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
                                      Row(
                                        children: [
                                          const Icon(Icons.sell, size: 16, color: AppColors.tertiary),
                                          const SizedBox(width: 6),
                                          Text(
                                            item.formattedPrice,
                                            style: AppTypography.labelLg.copyWith(
                                              color: AppColors.primaryContainer,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        item.isAvailable ? 'Pesan Sekarang' : 'Stok Kosong',
                                        style: AppTypography.labelSm.copyWith(
                                          color: item.isAvailable ? AppColors.secondary : AppColors.textSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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
}
