import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/custom_image.dart';
import '../../core/widgets/pill_button.dart';
import '../../data/models/menu_item.dart';
import '../../data/repositories/menu_repository.dart';
import 'widgets/menu_form_modal.dart';

class AdminMenuScreen extends StatefulWidget {
  const AdminMenuScreen({super.key});

  @override
  State<AdminMenuScreen> createState() => _AdminMenuScreenState();
}

class _AdminMenuScreenState extends State<AdminMenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openMenuModal([MenuItem? itemToEdit]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MenuFormModal(itemToEdit: itemToEdit),
    );
  }

  void _confirmDelete(MenuItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.borderHairline),
        ),
        title: Row(
          children: [
            const Icon(Icons.delete_outline, color: AppColors.error),
            const SizedBox(width: 8),
            Text('Hapus Menu', style: AppTypography.headlineSm),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus "${item.name}" dari katalog Dapur Kuliner?',
          style: AppTypography.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal', style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorContainer,
              foregroundColor: AppColors.error,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
            ),
            onPressed: () {
              context.read<MenuRepository>().deleteMenuItem(item.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.surfaceElevated,
                  content: Text('Menu berhasil dihapus.', style: AppTypography.bodySm),
                ),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuRepo = context.watch<MenuRepository>();
    final allItems = menuRepo.items;

    // Filtering
    final filteredItems = allItems.where((item) {
      final matchesCategory = _selectedCategory == 'Semua' ||
          item.category.toLowerCase().contains(_selectedCategory.toLowerCase());
      final matchesQuery = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.restaurantName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.code.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceBase,
      body: CustomScrollView(
        slivers: [
          // Admin App Bar
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.surfaceBase.withValues(alpha: 0.95),
            elevation: 0,
            toolbarHeight: 64,
            titleSpacing: 20,
            leading: Navigator.canPop(context)
                ? IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            // PERBAIKAN: Dibungkus dengan Expanded di dalam Row utama jika perlu, 
            // Namun di dalam title, kita menggunakan Expanded pada teks agar dinamis
            title: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(color: AppColors.borderHairline),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min, // Biarkan min agar tidak melar berlebih
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // PERBAIKAN: Flexible/Expanded untuk memotong teks jika kepanjangan
                  Flexible(
                    child: Text(
                      'Admin Portal • Dapur Kuliner',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.surfaceElevated,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                ),
                icon: const Icon(Icons.visibility, size: 16, color: AppColors.textPrimary),
                label: Text(
                  'Lihat Live',
                  style: AppTypography.labelSm.copyWith(color: AppColors.textPrimary),
                ),
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
              ),
              const SizedBox(width: 16),
            ],
          ),

          // Dashboard Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),

                  // Page Title
                  Text(
                    'Kelola Daftar Menu',
                    style: AppTypography.headlineLgMobile.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manajemen Katalog Menu & Informasi UMKM Gastronomi',
                    style: AppTypography.bodySm,
                  ),
                  const SizedBox(height: 16),

                  // KPI Stat Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildKpiCard(
                          label: 'Total Menu',
                          value: menuRepo.totalMenuCount.toString(),
                          badge: 'Aktif',
                          badgeIcon: Icons.trending_up,
                          badgeColor: AppColors.tertiary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildKpiCard(
                          label: 'Kategori',
                          value: menuRepo.categoriesCount.toString(),
                          badge: 'Terdaftar',
                          badgeColor: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildKpiCard(
                          label: 'Draft / Habis',
                          value: menuRepo.draftOrOutOfStockCount.toString(),
                          badge: 'Perlu Review',
                          badgeIcon: Icons.schedule,
                          badgeColor: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Primary CTA: Tambah Menu Baru
                  PillButton(
                    text: 'Tambah Menu Baru',
                    leadingIcon: Icons.add_circle,
                    height: 52,
                    onPressed: () => _openMenuModal(),
                  ),
                  const SizedBox(height: 16),

                  // Search Bar & Sort
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(9999),
                            border: Border.all(color: AppColors.borderHairline),
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: AppTypography.bodyMd,
                            decoration: InputDecoration(
                              hintText: 'Cari menu, resto, ID...',
                              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onChanged: (val) => setState(() => _searchQuery = val.trim()),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderHairline),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.swap_vert, size: 20, color: AppColors.textPrimary),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppColors.surfaceElevated,
                                content: Text('Diurutkan berdasarkan yang terbaru.', style: AppTypography.bodySm),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Category Filter Pills
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildFilterPill('Semua (${menuRepo.totalMenuCount})', 'Semua'),
                        const SizedBox(width: 8),
                        _buildFilterPill('Makanan Berat', 'Makanan Berat'),
                        const SizedBox(width: 8),
                        _buildFilterPill('Jajanan', 'Jajanan'),
                        const SizedBox(width: 8),
                        _buildFilterPill('Minuman', 'Minuman'),
                        const SizedBox(width: 8),
                        _buildFilterPill('Frozen Food', 'Frozen Food'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DAFTAR MENU AKTIF (${filteredItems.length} DITAMPILKAN)',
                        style: AppTypography.labelSm.copyWith(letterSpacing: 0.5),
                      ),
                      Text(
                        'Urut: Teranyar',
                        style: AppTypography.labelSm.copyWith(color: AppColors.primaryContainer),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Menu Items CRUD List
                  if (filteredItems.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      alignment: Alignment.center,
                      child: Text(
                        'Tidak ada menu yang sesuai dengan pencarian.',
                        style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredItems.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        return _buildMenuItemCrudCard(item, menuRepo);
                      },
                    ),
                  const SizedBox(height: 24),

                  // Quick Utilities & Sync Bar
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceElevated,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.cloud_sync, color: AppColors.primaryContainer, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Sinkronisasi Katalog', style: AppTypography.headlineSm.copyWith(fontSize: 14)),
                              const SizedBox(height: 2),
                              Text('Terakhir diperbarui beberapa saat yang lalu',
                                  style: AppTypography.bodySm.copyWith(fontSize: 11)),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.surfaceElevated,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          ),
                          icon: const Icon(Icons.file_download, size: 16, color: AppColors.textPrimary),
                          label: Text('Cadangkan', style: AppTypography.labelSm.copyWith(color: AppColors.textPrimary)),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppColors.surfaceElevated,
                                content: Text('Katalog berhasil dicadangkan ke memori lokal!', style: AppTypography.bodySm),
                              ),
                            );
                          },
                        ),
                      ],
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

  Widget _buildKpiCard({
    required String label,
    required String value,
    required String badge,
    IconData? badgeIcon,
    required Color badgeColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelSm),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.headlineMd.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (badgeIcon != null) ...[
                Icon(badgeIcon, size: 12, color: badgeColor),
                const SizedBox(width: 2),
              ],
              Text(
                badge,
                style: AppTypography.labelSm.copyWith(
                  fontSize: 10,
                  color: badgeColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String label, String categoryKey) {
    final isSelected = _selectedCategory == categoryKey;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = categoryKey),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryContainer : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.borderHairline,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMd.copyWith(
            color: isSelected ? AppColors.actionLight : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItemCrudCard(MenuItem item, MenuRepository menuRepo) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail with code badge
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    CustomImage(
                      imageUrl: item.imageUrl,
                      width: 80,
                      height: 80,
                    ),
                    Positioned(
                      top: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.code,
                          style: AppTypography.labelSm.copyWith(fontSize: 9, color: AppColors.textPrimary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              // Title, UMKM, Price, and Status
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
                            color: AppColors.tertiary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            item.category,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.tertiary,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: item.isAvailable
                                ? AppColors.successContainer.withValues(alpha: 0.6)
                                : AppColors.secondaryContainer.withValues(alpha: 0.3),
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
                                  color: item.isAvailable ? AppColors.success : AppColors.secondary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                item.isAvailable ? 'Tersedia' : 'Habis / Nonaktif',
                                style: AppTypography.labelSm.copyWith(
                                  color: item.isAvailable ? AppColors.success : AppColors.secondary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.name,
                      style: AppTypography.headlineSm.copyWith(fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.storefront, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          'UMKM: ${item.restaurantName}',
                          style: AppTypography.bodySm.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.formattedPrice,
                      style: AppTypography.headlineSm.copyWith(
                        color: AppColors.primaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 10),

          // Action buttons: Edit, Delete, Toggle App Visibility
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.surfaceElevated,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                    icon: const Icon(Icons.edit, size: 16, color: AppColors.primaryContainer),
                    label: Text(
                      'Edit',
                      style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary),
                    ),
                    onPressed: () => _openMenuModal(item),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                      onPressed: () => _confirmDelete(item),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    'Tampil di App',
                    style: AppTypography.labelSm.copyWith(fontSize: 11),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: item.isPublished,
                    activeColor: AppColors.primaryContainer,
                    onChanged: (val) => menuRepo.togglePublish(item.id),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}