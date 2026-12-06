import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/custom_image.dart';
import '../../core/widgets/live_pulse_dot.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/top_toast.dart';
import '../../data/models/menu_item.dart';
import '../../data/models/restaurant.dart';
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
  int _activeTab = 0;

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

  void _openPartnerModal([Restaurant? partnerToEdit]) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: partnerToEdit?.name ?? '');
    final waCtrl =
        TextEditingController(text: partnerToEdit?.whatsappNumber ?? '');
    final addressCtrl =
        TextEditingController(text: partnerToEdit?.displayAddress ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          top: 20,
          left: 20,
          right: 20,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: AppColors.borderHairline)),
        ),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  partnerToEdit == null
                      ? 'Tambah Mitra UMKM'
                      : 'Edit Mitra UMKM',
                  style: AppTypography.headlineMd,
                ),
                const SizedBox(height: 16),
                Text('Nama UMKM', style: AppTypography.labelSm),
                const SizedBox(height: 6),
                TextFormField(
                  controller: nameCtrl,
                  style: AppTypography.bodyMd,
                  decoration: InputDecoration(
                    hintText: 'Contoh: Warung Mbak Sari',
                    filled: true,
                    fillColor: AppColors.surfaceElevated,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppColors.borderHairline),
                    ),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                Text('Nomor WhatsApp', style: AppTypography.labelSm),
                const SizedBox(height: 6),
                TextFormField(
                  controller: waCtrl,
                  keyboardType: TextInputType.phone,
                  style: AppTypography.bodyMd,
                  decoration: InputDecoration(
                    hintText: '081234567890',
                    filled: true,
                    fillColor: AppColors.surfaceElevated,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppColors.borderHairline),
                    ),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Nomor WA wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                Text('Alamat (Sekitar Polimedia)', style: AppTypography.labelSm),
                const SizedBox(height: 6),
                TextFormField(
                  controller: addressCtrl,
                  maxLines: 2,
                  style: AppTypography.bodyMd,
                  decoration: InputDecoration(
                    hintText: 'Jl. Srengseng Sawah, Jagakarsa',
                    filled: true,
                    fillColor: AppColors.surfaceElevated,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppColors.borderHairline),
                    ),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Alamat wajib diisi'
                      : null,
                ),
                const SizedBox(height: 20),
                PillButton(
                  text: partnerToEdit == null
                      ? 'Simpan Mitra'
                      : 'Perbarui Mitra',
                  leadingIcon: Icons.storefront,
                  height: 48,
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    final menuRepo = context.read<MenuRepository>();
                    if (partnerToEdit == null) {
                      menuRepo.addPartner(
                        Restaurant(
                          id: 'resto_${DateTime.now().millisecondsSinceEpoch}',
                          name: nameCtrl.text.trim(),
                          whatsappNumber: waCtrl.text.trim(),
                          address: addressCtrl.text.trim(),
                          location: addressCtrl.text.trim(),
                        ),
                      );
                    } else {
                      menuRepo.updatePartner(
                        partnerToEdit.copyWith(
                          name: nameCtrl.text.trim(),
                          whatsappNumber: waCtrl.text.trim(),
                          address: addressCtrl.text.trim(),
                          location: addressCtrl.text.trim(),
                        ),
                      );
                    }
                    Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDeletePartner(Restaurant partner) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.borderHairline),
        ),
        title: Row(
          children: [
            const Icon(Icons.delete_outline, color: AppColors.error),
            const SizedBox(width: 8),
            Text('Hapus Mitra', style: AppTypography.headlineSm.copyWith(color: AppColors.textOnSurface)),
          ],
        ),
        content: Text(
          'Hapus mitra "${partner.name}" dari daftar UMKM?',
          style: AppTypography.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style:
                  AppTypography.labelMd.copyWith(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorContainer,
              foregroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
            onPressed: () {
              context.read<MenuRepository>().deletePartner(partner.id);
              Navigator.pop(ctx);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _confirmResetData() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.borderHairline),
        ),
        title: Row(
          children: [
            const Icon(Icons.restart_alt, color: AppColors.error),
            const SizedBox(width: 8),
            Text('Reset ke Data Awal', style: AppTypography.headlineSm.copyWith(color: AppColors.textOnSurface)),
          ],
        ),
        content: Text(
          'Semua perubahan menu dan mitra UMKM akan dikembalikan ke data awal. Lanjutkan?',
          style: AppTypography.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style:
                  AppTypography.labelMd.copyWith(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorContainer,
              foregroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
            onPressed: () async {
              await context.read<MenuRepository>().resetToDefaultData();
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (!mounted) return;
              TopToast.show(
                context,
                message: 'Data menu & mitra berhasil direset ke data awal.',
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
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
            Text('Hapus Menu', style: AppTypography.headlineSm.copyWith(color: AppColors.textOnSurface)),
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
              TopToast.show(
                context,
                message: 'Menu berhasil dihapus.',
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
                color: AppColors.background.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(color: AppColors.border),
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
              TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.background.withValues(alpha: 0.85),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9999),
                    side: const BorderSide(color: AppColors.border),
                  ),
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

                  // Tab Switcher: Kelola Menu vs Kelola Mitra UMKM
                  Row(
                    children: [
                      Expanded(
                        child: _buildAdminTabPill(
                          label: 'Kelola Menu',
                          icon: Icons.restaurant_menu,
                          isSelected: _activeTab == 0,
                          onTap: () => setState(() => _activeTab = 0),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildAdminTabPill(
                          label: 'Kelola Mitra UMKM',
                          icon: Icons.storefront,
                          isSelected: _activeTab == 1,
                          onTap: () => setState(() => _activeTab = 1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_activeTab == 0) ...[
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
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.borderOnSurface),
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: AppTypography.bodySm.copyWith(
                              fontSize: 13,
                              color: AppColors.textOnSurface,
                            ),
                            decoration: InputDecoration(
                              filled: false,
                              hintText: 'Cari menu, resto, ID...',
                              hintStyle: AppTypography.bodySm.copyWith(
                                color: AppColors.textSecondaryOnSurface,
                              ),
                              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textSecondaryOnSurface),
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
                          color: AppColors.background.withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.swap_vert, size: 20, color: AppColors.textPrimary),
                          onPressed: () {
                            TopToast.show(
                              context,
                              message: 'Diurutkan berdasarkan yang terbaru.',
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
                  const SizedBox(height: 24),

                  // Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'DAFTAR MENU AKTIF (${filteredItems.length} DITAMPILKAN)',
                          style: AppTypography.labelSm.copyWith(letterSpacing: 0.5),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Urut: Teranyar',
                        style: AppTypography.labelSm.copyWith(color: AppColors.primaryContainer),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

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
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        final nextAvailable = !item.isAvailable;
                        final actionColor =
                            nextAvailable ? AppColors.success : AppColors.secondary;
                        return Dismissible(
                          key: ValueKey('admin_menu_${item.id}'),
                          direction: DismissDirection.startToEnd,
                          background: Container(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.only(left: 20),
                            decoration: BoxDecoration(
                              color: actionColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: actionColor.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  nextAvailable
                                      ? Icons.check_circle_outline
                                      : Icons.pause_circle_outline,
                                  color: actionColor,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  nextAvailable ? 'Tandai Tersedia' : 'Tandai Habis',
                                  style: AppTypography.labelMd.copyWith(
                                    color: actionColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          confirmDismiss: (_) async {
                            HapticFeedback.mediumImpact();
                            await menuRepo.updateMenuItem(
                              item.copyWith(isAvailable: nextAvailable),
                            );
                            if (!context.mounted) return false;
                            TopToast.show(
                              context,
                              message:
                                  '${item.name} ditandai ${nextAvailable ? "Tersedia" : "Habis"}.',
                            );
                            return false;
                          },
                          child: _buildMenuItemCrudCard(item, menuRepo),
                        );
                      },
                    ),
                  ] else ...[
                    PillButton(
                      text: 'Tambah Mitra UMKM',
                      leadingIcon: Icons.add_business,
                      height: 52,
                      onPressed: () => _openPartnerModal(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'DAFTAR MITRA UMKM (${menuRepo.partners.length})',
                      style: AppTypography.labelSm.copyWith(letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 12),
                    if (menuRepo.partners.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(32),
                        alignment: Alignment.center,
                        child: Text(
                          'Belum ada mitra UMKM terdaftar.',
                          style: AppTypography.bodyMd
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: menuRepo.partners.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final partner = menuRepo.partners[index];
                          return _buildPartnerCrudCard(partner);
                        },
                      ),
                  ],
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
                              Text('Sinkronisasi Katalog', style: AppTypography.headlineSm.copyWith(fontSize: 14, color: AppColors.textOnSurface)),
                              const SizedBox(height: 2),
                              Text('Terakhir diperbarui beberapa saat yang lalu',
                                  style: AppTypography.bodySm.copyWith(fontSize: 11)),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.errorContainer
                                .withValues(alpha: 0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                          ),
                          icon: const Icon(
                            Icons.restart_alt,
                            size: 16,
                            color: AppColors.error,
                          ),
                          label: Text(
                            'Reset ke Data Awal',
                            style: AppTypography.labelSm
                                .copyWith(color: AppColors.error),
                          ),
                          onPressed: _confirmResetData,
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

  Widget _buildAdminTabPill({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color:
                  isSelected ? AppColors.actionLight : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSm.copyWith(
                  color: isSelected
                      ? AppColors.actionLight
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnerCrudCard(Restaurant partner) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.storefront,
              color: AppColors.primaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  partner.name,
                  style: AppTypography.headlineSm.copyWith(
                    fontSize: 15,
                    color: AppColors.textOnSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  partner.whatsappNumber.isNotEmpty
                      ? 'WA: ${partner.whatsappNumber}'
                      : 'WA: Belum diisi',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.textOnSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  partner.displayAddress.isNotEmpty
                      ? partner.displayAddress
                      : 'Alamat belum diisi',
                  style: AppTypography.bodySm.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondaryOnSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.edit_outlined,
              size: 20,
              color: AppColors.textOnSurface,
            ),
            onPressed: () => _openPartnerModal(partner),
          ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline,
              size: 20,
              color: AppColors.error,
            ),
            onPressed: () => _confirmDeletePartner(partner),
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
          Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: AppColors.textSecondaryOnSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.headlineMd.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textOnSurface,
            ),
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
          color: isSelected
              ? AppColors.primary
              : AppColors.background.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.border,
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
      padding: const EdgeInsets.all(18),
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
                      style: AppTypography.headlineSm.copyWith(
                        fontSize: 15,
                        color: AppColors.textOnSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.storefront, size: 14, color: AppColors.textSecondaryOnSurface),
                        const SizedBox(width: 4),
                        Text(
                          'UMKM: ${item.restaurantName}',
                          style: AppTypography.bodySm.copyWith(
                            fontSize: 12,
                            color: AppColors.textSecondaryOnSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.formattedPrice,
                      style: AppTypography.headlineSm.copyWith(
                        color: AppColors.textOnSurface,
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
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                    icon: const Icon(Icons.edit, size: 16, color: AppColors.secondary),
                    label: Text(
                      'Edit',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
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