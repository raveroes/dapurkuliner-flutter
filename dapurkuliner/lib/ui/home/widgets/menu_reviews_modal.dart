import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_image.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../data/models/menu_item.dart';
import '../../../data/models/menu_review.dart';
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surfaceElevated,
          content: Text(
            'Tulis komentar ulasan terlebih dahulu.',
            style: AppTypography.bodySm,
          ),
        ),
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceElevated,
        content: Text('Ulasan berhasil disimpan!', style: AppTypography.bodySm),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final reviewRepo = context.watch<ReviewRepository>();
    final profile = context.watch<UserRepository>().profile;
    final reviews = reviewRepo.getReviewsForMenu(widget.item.id);
    final avgRating = reviewRepo.getAverageRating(widget.item.id);
    final hasUserReview = reviews.any(
      (r) =>
          r.userEmail.trim().toLowerCase() ==
          profile.email.trim().toLowerCase(),
    );

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                CustomImage(
                  imageUrl: widget.item.imageUrl,
                  width: 56,
                  height: 56,
                  borderRadius: BorderRadius.circular(14),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.name,
                        style: AppTypography.headlineSm,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.item.restaurantName} • ${widget.item.formattedPrice}',
                        style: AppTypography.bodySm,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
          ),
          const Divider(height: 1, color: AppColors.borderHairline),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                          style: AppTypography.headlineSm.copyWith(fontSize: 15),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: List.generate(5, (index) {
                            final starValue = index + 1;
                            final isSelected = starValue <= _selectedRating;
                            return IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              icon: Icon(
                                isSelected ? Icons.star : Icons.star_border,
                                color: isSelected
                                    ? AppColors.tertiary
                                    : AppColors.textSecondary,
                                size: 28,
                              ),
                              onPressed: () =>
                                  setState(() => _selectedRating = starValue),
                            );
                          }),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _commentController,
                          maxLines: 3,
                          style: AppTypography.bodyMd,
                          decoration: InputDecoration(
                            hintText: 'Tulis pengalaman rasa & porsi menu ini...',
                            hintStyle: AppTypography.bodySm,
                            filled: true,
                            fillColor: AppColors.surfaceContainer,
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
                    style: AppTypography.headlineSm.copyWith(fontSize: 15),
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
                                      style: AppTypography.headlineSm
                                          .copyWith(fontSize: 14),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    _formatDate(r.createdAt),
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.textSecondary,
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
                                        ? AppColors.tertiary
                                        : AppColors.textSecondary,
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
            ),
          ),
        ],
      ),
    );
  }
}
