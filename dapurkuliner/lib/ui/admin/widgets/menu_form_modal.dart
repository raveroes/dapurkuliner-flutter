import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../data/models/menu_item.dart';
import '../../../data/repositories/menu_repository.dart';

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
  late TextEditingController _restaurantController;

  String _selectedCategory = 'Makanan Berat';
  bool _isPublished = true;
  String _imagePath = '';

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final item = widget.itemToEdit;
    _nameController = TextEditingController(text: item?.name ?? '');
    _priceController = TextEditingController(
        text: item != null ? item.price.toInt().toString() : '');
    _restaurantController =
        TextEditingController(text: item?.restaurantName ?? 'Soto Cak Har');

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
    _restaurantController.dispose();
    super.dispose();
  }

  // Fungsi untuk memilih gambar dari Galeri
  Future<void> _pickImageFromGallery() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
      final restaurant = _restaurantController.text.trim();

      final menuRepo = context.read<MenuRepository>();

      if (widget.itemToEdit == null) {
        // Tambah Menu Baru
        final newItem = MenuItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          code: 'MN-${DateTime.now().second}',
          name: name,
          category: _selectedCategory,
          price: price,
          restaurantName: restaurant,
          imageUrl: _imagePath,
          isPublished: _isPublished,
          isAvailable: true,
        );
        menuRepo.addMenuItem(newItem);
      } else {
        // Edit Menu
        final updatedItem = widget.itemToEdit!.copyWith(
          name: name,
          category: _selectedCategory,
          price: price,
          restaurantName: restaurant,
          imageUrl: _imagePath,
          isPublished: _isPublished,
        );
        menuRepo.updateMenuItem(updatedItem);
      }

      Navigator.pop(context);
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
                          color: AppColors.primaryContainer,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        isEditing ? 'Edit Menu Kuliner' : 'Tambah Menu Kuliner Baru',
                        style: AppTypography.headlineSm.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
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
                    image: _imagePath.isNotEmpty
                        ? DecorationImage(
                            image: _imagePath.startsWith('http')
                                ? NetworkImage(_imagePath) as ImageProvider
                                : FileImage(File(_imagePath)),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _imagePath.isEmpty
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
              TextFormField(
                controller: _restaurantController,
                style: AppTypography.bodyMd,
                decoration: _inputDecoration('Nama Tempat Makan / Resto'),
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
                      onPressed: () => Navigator.pop(context),
                      child: Text('Batal', style: AppTypography.labelMd),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PillButton(
                      text: isEditing ? 'Simpan Perubahan' : 'Simpan Menu',
                      height: 48,
                      onPressed: _submitForm,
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