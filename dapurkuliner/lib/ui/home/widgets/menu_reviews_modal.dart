import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_image.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/top_toast.dart';
import '../../../data/models/menu_item.dart';
import '../../../data/models/menu_review.dart';
import '../../../data/models/restaurant.dart';
import '../../../data/repositories/menu_repository.dart';
import '../../../data/repositories/review_repository.dart';
import '../../../data/repositories/user_repository.dart';

void showMenuReviewsModal(BuildContext context, MenuItem item) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => MenuReviewsModal(item: item),
  );
}

class MenuReviewsModal extends StatefulWidget {
  final MenuItem item;

  const MenuReviewsModal({super.key, required this.item});

  @override
  State<MenuReviewsModal> createState() => _MenuReviewsModalState();
}

class _MenuReviewsModalState extends State<MenuReviewsModal> {
  static const Map<int, String> _ratingLabels = {
    1: 'Kurang Cocok 😕',
    2: 'Biasa Saja 😐',
    3: 'Lumayan Enak 🙂',
    4: 'Enak Banget! 😋',
    5: 'Wajib Coba! 🔥',
  };

  final TextEditingController _commentController = TextEditingController();
  int _selectedRating = 5;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final profile = context.read<UserRepository>().profile;
      final reviews =
          context.read<ReviewRepository>().getReviewsForMenu(widget.item.id);
      final existing = reviews.where(
        (r) =>
            r.userEmail.trim().toLowerCase() ==
            profile.email.trim().toLowerCase(),
      );
      if (existing.isNotEmpty) {
        _selectedRating = existing.first.rating;
        _commentController.text = existing.first.comment;
      }
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    final profile = context.read<UserRepository>().profile;
    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      TopToast.show(
        context,
        message: 'Tulis komentar ulasan terlebih dahulu.',
        isError: true,
      );
      return;
    }

    final email = profile.email.trim().isNotEmpty
        ? profile.email.trim()
        : 'tamu@dapurkuliner.local';
    final name =
        profile.name.trim().isNotEmpty ? profile.name.trim() : 'Pengguna';

    final review = MenuReview(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      menuId: widget.item.id,
      userEmail: email,
      userName: name,
      rating: _selectedRating,
      comment: comment,
      createdAt: DateTime.now(),
    );

    await context.read<ReviewRepository>().addOrUpdateReview(review);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    TopToast.show(
      context,
      message: 'Ulasan berhasil disimpan!',
    );
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  String _normalizeWhatsApp(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('08')) {
      return '62${digits.substring(1)}';
    }
    return digits;
  }

  Future<void> _launchWhatsApp(String normalizedPhone) async {
    final message = Uri.encodeComponent(
      'Halo ${widget.item.restaurantName}, saya ingin pesan ${widget.item.name} (${widget.item.formattedPrice}) dari Dapur Kuliner.',
    );
    final uri = Uri.parse('https://wa.me/$normalizedPhone?text=$message');
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      TopToast.show(
        context,
        message: 'Tidak dapat membuka WhatsApp.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reviewRepo = context.watch<ReviewRepository>();
    final menuRepo = context.watch<MenuRepository>();
    final profile = context.watch<UserRepository>().profile;
    final reviews = reviewRepo.getReviewsForMenu(widget.item.id);
    final avgRating = reviewRepo.getAverageRating(widget.item.id);
    final hasUserReview = reviews.any(
      (r) =>
          r.userEmail.trim().toLowerCase() ==
          profile.email.trim().toLowerCase(),
    );

    final Restaurant? partner = menuRepo.partners
        .where(
          (p) =>
              p.name.trim().toLowerCase() ==
              widget.item.restaurantName.trim().toLowerCase(),
        )
        .firstOrNull;
    final normalizedPhone = _normalizeWhatsApp(partner?.whatsappNumber ?? '');
    final hasValidWa = normalizedPhone.length >= 10;
    final partnerAddress =
        (partner != null && partner.displayAddress.trim().isNotEmpty)
            ? partner.displayAddress
            : 'Depok, Jawa Barat';

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.68,
        minChildSize: 0.45,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(top: BorderSide(color: AppColors.borderHairline)),
            ),
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: CustomImage(
                    imageUrl: widget.item.imageUrl,
                    width: double.infinity,
                    height: 180,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              widget.item.category,
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.secondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.item.name,
                            style: AppTypography.headlineMd.copyWith(
                              color: AppColors.textOnSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Text(
                        '⭐ ${avgRating.toStringAsFixed(1)} (${reviews.length})',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.tertiary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  widget.item.formattedPrice,
                  style: AppTypography.headlineSm.copyWith(
                    color: AppColors.textOnSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.item.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    widget.item.description,
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.textSecondaryOnSurface,
                      height: 1.5,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderOnSurface),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storefront,
                        color: AppColors.textOnSurface,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.item.restaurantName,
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
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 13,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    partnerAddress,
                                    style: AppTypography.bodySm
                                        .copyWith(fontSize: 12),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (hasValidWa)
                  PillButton(
                    text: 'Pesan via WhatsApp',
                    leadingIcon: Icons.chat_outlined,
                    height: 48,
                    onPressed: () => _launchWhatsApp(normalizedPhone),
                  )
                else
                  Container(
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Nomor WhatsApp mitra belum tersedia',
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
                const Divider(height: 1, color: AppColors.borderHairline),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderHairline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasUserReview ? 'Perbarui Ulasan Anda' : 'Beri Ulasan',
                        style: AppTypography.headlineSm.copyWith(
                          fontSize: 15,
                          color: AppColors.textOnSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                        Row(
                          children: List.generate(5, (index) {
                            final starValue = index + 1;
                            final isSelected = starValue <= _selectedRating;
                            final isActiveStar = starValue == _selectedRating;
                            return IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              icon: AnimatedScale(
                                scale: isActiveStar ? 1.25 : 1.0,
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutBack,
                                child: Icon(
                                  isSelected ? Icons.star : Icons.star_border,
                                  color: isSelected
                                      ? const Color(0xFF15803D)
                                      : AppColors.textSecondaryOnSurface,
                                  size: 28,
                                ),
                              ),
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                setState(() => _selectedRating = starValue);
                              },
                            );
                          }),
                        ),
                        const SizedBox(height: 6),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Align(
                            key: ValueKey(_selectedRating),
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _ratingLabels[_selectedRating] ?? '',
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.textOnSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _commentController,
                          maxLines: 3,
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.textOnSurface,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Tulis pengalaman rasa & porsi menu ini...',
                            hintStyle: AppTypography.bodySm.copyWith(
                              color: AppColors.textSecondaryOnSurface,
                            ),
                            filled: true,
                            fillColor: AppColors.surfaceElevated,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: AppColors.borderHairline,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: AppColors.borderHairline,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: AppColors.primaryContainer,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        PillButton(
                          text:
                              hasUserReview ? 'Perbarui Ulasan' : 'Kirim Ulasan',
                          leadingIcon: Icons.rate_review,
                          height: 44,
                          onPressed: _submitReview,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Ulasan Pembeli (${reviews.length})',
                    style: AppTypography.headlineSm.copyWith(
                      fontSize: 15,
                      color: AppColors.textOnSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (reviews.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.reviews_outlined,
                            color: AppColors.textSecondary,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Belum ada ulasan untuk menu ini.',
                            style: AppTypography.bodySm,
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: reviews.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final r = reviews[index];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderHairline),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      r.userName,
                                      style: AppTypography.headlineSm.copyWith(
                                        fontSize: 14,
                                        color: AppColors.textOnSurface,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    _formatDate(r.createdAt),
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.textSecondaryOnSurface,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: List.generate(
                                  5,
                                  (i) => Icon(
                                    i < r.rating
                                        ? Icons.star
                                        : Icons.star_border,
                                    size: 14,
                                    color: i < r.rating
                                        ? const Color(0xFF15803D)
                                        : AppColors.textSecondaryOnSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(r.comment, style: AppTypography.bodySm),
                            ],
                          ),
                        );
                      },
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
