import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_image.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../data/models/menu_item.dart';
import '../../../data/repositories/menu_repository.dart';
import '../../../data/services/storage_service.dart';

class MenuFormModal extends StatefulWidget {
  final MenuItem? itemToEdit;

  const MenuFormModal({super.key, this.itemToEdit});

  @override
  State<MenuFormModal> createState() => _MenuFormModalState();
}

class _MenuFormModalState extends State<MenuFormModal> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _priceController;

  String _selectedCategory = 'Makanan Berat';
  String? _selectedRestaurantName;
  bool _isPublished = true;
  String _imagePath = '';
  XFile? _pickedImageFile;
  Uint8List? _pickedImageBytes;
  bool _isSaving = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final item = widget.itemToEdit;
    _nameController = TextEditingController(text: item?.name ?? '');
    _priceController = TextEditingController(
        text: item != null ? item.price.toInt().toString() : '');
    _selectedRestaurantName = item?.restaurantName;

    if (item != null) {
      _selectedCategory = item.category;
      _isPublished = item.isPublished;
      _imagePath = item.imageUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  // Fungsi untuk memilih gambar dari Galeri
  Future<void> _pickImageFromGallery() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 800,
    );

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pickedImageFile = pickedFile;
        _pickedImageBytes = bytes;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);

    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
    final menuRepo = context.read<MenuRepository>();
    final restaurant = (_selectedRestaurantName != null &&
            _selectedRestaurantName!.isNotEmpty)
        ? _selectedRestaurantName!
        : (menuRepo.partners.isNotEmpty ? menuRepo.partners.first.name : '');

    try {
      String imageUrlToSave = _imagePath;
      if (_pickedImageFile != null) {
        imageUrlToSave = await StorageService().uploadImage(
          file: _pickedImageFile!,
          folder: 'menus',
        );
      }

      if (widget.itemToEdit == null) {
        // Tambah Menu Baru
        final newItem = MenuItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          code: 'MN-${DateTime.now().second}',
          name: name,
          category: _selectedCategory,
          price: price,
          restaurantName: restaurant,
          imageUrl: imageUrlToSave,
          isPublished: _isPublished,
          isAvailable: true,
        );
        await menuRepo.addMenuItem(newItem);
      } else {
        // Edit Menu
        final updatedItem = widget.itemToEdit!.copyWith(
          name: name,
          category: _selectedCategory,
          price: price,
          restaurantName: restaurant,
          imageUrl: imageUrlToSave,
          isPublished: _isPublished,
        );
        await menuRepo.updateMenuItem(updatedItem);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Gagal mengunggah foto menu: $e',
            style: AppTypography.bodySm.copyWith(color: Colors.white),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.itemToEdit != null;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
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
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Modal Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title & Close Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FORMULIR ADMIN',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondaryOnSurface,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        isEditing ? 'Edit Menu Kuliner' : 'Tambah Menu Kuliner Baru',
                        style: AppTypography.headlineSm.copyWith(
                          fontSize: 18,
                          color: AppColors.textOnSurface,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textSecondaryOnSurface),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // AREA UPLOAD GAMBAR DARI GALERI (URL & Preset Dihapus)
              Text('Foto Produk', style: AppTypography.labelSm),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImageFromGallery,
                child: Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderHairline),
                    image: _pickedImageBytes != null
                        ? DecorationImage(
                            image: MemoryImage(_pickedImageBytes!),
                            fit: BoxFit.cover,
                          )
                        : (CustomImage.resolveImageProvider(_imagePath) != null
                            ? DecorationImage(
                                image: CustomImage.resolveImageProvider(_imagePath)!,
                                fit: BoxFit.cover,
                              )
                            : null),
                  ),
                  child: _pickedImageBytes == null && _imagePath.isEmpty
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: AppColors.surfaceContainer,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.add_a_photo_rounded,
                                color: AppColors.primaryContainer,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Pilih Gambar dari Galeri',
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Format JPG/PNG disarankan',
                              style: AppTypography.bodySm.copyWith(fontSize: 11),
                            ),
                          ],
                        )
                      : Container(
                          alignment: Alignment.bottomRight,
                          padding: const EdgeInsets.all(10),
                          child: CircleAvatar(
                            backgroundColor: Colors.black54,
                            radius: 18,
                            child: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Nama Hidangan
              Text('Nama Hidangan', style: AppTypography.labelSm),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                style: AppTypography.bodyMd,
                decoration: _inputDecoration('Contoh: Soto Ayam Lamongan'),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Nama hidangan wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // Kategori & Harga Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kategori', style: AppTypography.labelSm),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _selectedCategory,
                          dropdownColor: AppColors.surfaceElevated,
                          style: AppTypography.bodyMd,
                          decoration: _inputDecoration(''),
                          items: const [
                            DropdownMenuItem(value: 'Makanan Berat', child: Text('Makanan Berat')),
                            DropdownMenuItem(value: 'Jajanan', child: Text('Jajanan')),
                            DropdownMenuItem(value: 'Minuman', child: Text('Minuman')),
                            DropdownMenuItem(value: 'Frozen Food', child: Text('Frozen Food')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedCategory = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Harga (Rp)', style: AppTypography.labelSm),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          style: AppTypography.bodyMd,
                          decoration: _inputDecoration('15000'),
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Harga wajib diisi' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Mitra UMKM
              Text('Pilih Mitra UMKM', style: AppTypography.labelSm),
              const SizedBox(height: 6),
              Builder(
                builder: (context) {
                  final partners = context.watch<MenuRepository>().partners;
                  final partnerNames =
                      partners.map((p) => p.name).toSet().toList();
                  if (_selectedRestaurantName != null &&
                      _selectedRestaurantName!.isNotEmpty &&
                      !partnerNames.contains(_selectedRestaurantName)) {
                    partnerNames.insert(0, _selectedRestaurantName!);
                  }
                  final effectiveValue = (_selectedRestaurantName != null &&
                          partnerNames.contains(_selectedRestaurantName))
                      ? _selectedRestaurantName
                      : (partnerNames.isNotEmpty ? partnerNames.first : null);

                  return DropdownButtonFormField<String>(
                    value: effectiveValue,
                    dropdownColor: AppColors.surfaceElevated,
                    style: AppTypography.bodyMd,
                    decoration: _inputDecoration('Pilih Mitra UMKM'),
                    items: partnerNames
                        .map(
                          (name) => DropdownMenuItem<String>(
                            value: name,
                            child: Text(
                              name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _selectedRestaurantName = val),
                    validator: (val) => val == null || val.isEmpty
                        ? 'Mitra UMKM wajib dipilih'
                        : null,
                  );
                },
              ),
              const SizedBox(height: 18),

              // Status Terbit (PERBAIKAN OVERFLOW)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderHairline),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // PERBAIKAN: Dibungkus Expanded agar teks panjang tidak menabrak switch
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Langsung Terbitkan',
                            style: AppTypography.headlineSm.copyWith(fontSize: 14),
                          ),
                          Text(
                            'Menu dapat langsung dilihat oleh pembeli',
                            style: AppTypography.bodySm.copyWith(fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Switch(
                      value: _isPublished,
                      activeColor: AppColors.primaryContainer,
                      onChanged: (val) => setState(() => _isPublished = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.surfaceElevated,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                      ),
                      onPressed: _isSaving ? null : () => Navigator.pop(context),
                      child: Text('Batal', style: AppTypography.labelMd),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PillButton(
                      text: _isSaving
                          ? 'Menyimpan...'
                          : (isEditing ? 'Simpan Perubahan' : 'Simpan Menu'),
                      height: 48,
                      isLoading: _isSaving,
                      onPressed: _isSaving ? null : _submitForm,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
      filled: true,
      fillColor: AppColors.surfaceElevated,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.borderHairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.borderHairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primaryContainer),
      ),
    );
  }
}