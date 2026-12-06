import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_image.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../data/models/menu_item.dart';
import '../../../data/repositories/menu_repository.dart';
import 'menu_reviews_modal.dart';

void showRandomMenuWheelModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const RandomMenuWheelModal(),
  );
}

class RandomMenuWheelModal extends StatefulWidget {
  const RandomMenuWheelModal({super.key});

  @override
  State<RandomMenuWheelModal> createState() => _RandomMenuWheelModalState();
}

class _RandomMenuWheelModalState extends State<RandomMenuWheelModal> {
  final FixedExtentScrollController _wheelController =
      FixedExtentScrollController();
  final Random _random = Random();
  int _selectedIndex = 0;
  bool _isSpinning = false;

  @override
  void dispose() {
    _wheelController.dispose();
    super.dispose();
  }

  Future<void> _spinWheel(int itemCount) async {
    if (itemCount <= 1 || _isSpinning) return;
    setState(() => _isSpinning = true);
    final extraRounds = (1 + _random.nextInt(2)) * itemCount;
    final randomOffset = _random.nextInt(itemCount);
    final target = _wheelController.selectedItem + extraRounds + randomOffset;

    await _wheelController.animateToItem(
      target,
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeOutQuart,
    );
    if (!mounted) return;
    setState(() => _isSpinning = false);
  }

  @override
  Widget build(BuildContext context) {
    final activeMenus = context
        .watch<MenuRepository>()
        .publishedItems
        .where((m) => m.isAvailable)
        .toList();

    final currentItem = activeMenus.isNotEmpty
        ? activeMenus[_selectedIndex % activeMenus.length]
        : null;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.borderHairline)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(9999),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.casino_outlined,
                  color: AppColors.secondary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bingung Mau Makan Apa?',
                      style: AppTypography.headlineSm.copyWith(
                        color: AppColors.textOnSurface,
                      ),
                    ),
                    Text(
                      'Putar roda untuk pilih menu acak hari ini.',
                      style: AppTypography.bodySm.copyWith(
                        fontSize: 12,
                        color: AppColors.textSecondaryOnSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (activeMenus.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                'Belum ada menu tersedia untuk diacak.',
                style: AppTypography.bodySm,
              ),
            )
          else ...[
            SizedBox(
              height: 210,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  IgnorePointer(
                    child: Container(
                      height: 76,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.primaryContainer.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                  ),
                  ListWheelScrollView.useDelegate(
                    controller: _wheelController,
                    itemExtent: 76,
                    perspective: 0.003,
                    diameterRatio: 1.6,
                    physics: const FixedExtentScrollPhysics(),
                    onSelectedItemChanged: (index) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _selectedIndex = index % activeMenus.length;
                      });
                    },
                    childDelegate: ListWheelChildLoopingListDelegate(
                      children: activeMenus
                          .map((menu) => _WheelMenuTile(menu: menu))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        _isSpinning ? null : () => _spinWheel(activeMenus.length),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: AppColors.textOnSurface,
                      side: const BorderSide(color: AppColors.textOnSurface),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9999),
                      ),
                    ),
                    icon: const Icon(Icons.casino_outlined, size: 18),
                    label: Text(
                      _isSpinning ? 'Mengacak...' : 'Acak Sekarang',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.textOnSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PillButton(
                    text: 'Lihat Detail & Pesan',
                    height: 48,
                    onPressed: currentItem == null || _isSpinning
                        ? () {}
                        : () {
                            Navigator.of(context).pop();
                            showMenuReviewsModal(context, currentItem);
                          },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _WheelMenuTile extends StatelessWidget {
  final MenuItem menu;

  const _WheelMenuTile({required this.menu});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CustomImage(
            imageUrl: menu.imageUrl,
            width: 48,
            height: 48,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  menu.name,
                  style: AppTypography.headlineSm.copyWith(
                    fontSize: 14,
                    color: AppColors.textOnSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${menu.restaurantName} • ${menu.formattedPrice}',
                  style: AppTypography.bodySm.copyWith(fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
