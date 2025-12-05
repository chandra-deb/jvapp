import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/review_model.dart';
import '../common/star_rating.dart';

/// A card widget to display a single review
class ReviewCard extends StatelessWidget {
  /// The review to display
  final ReviewModel review;

  /// Whether this review belongs to the current user
  final bool isOwnReview;

  /// Callback when edit button is pressed
  final VoidCallback? onEdit;

  /// Callback when delete button is pressed
  final VoidCallback? onDelete;

  /// Whether to show the entity name (useful in profile view)
  final String? entityName;

  const ReviewCard({
    super.key,
    required this.review,
    this.isOwnReview = false,
    this.onEdit,
    this.onDelete,
    this.entityName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isOwnReview
            ? AppColors.chineseRed.withValues(alpha: 0.05)
            : AppColors.pureWhite,
        borderRadius: BorderRadius.circular(12),
        border: isOwnReview
            ? Border.all(color: AppColors.chineseRed.withValues(alpha: 0.2))
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with user info and rating
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              _buildAvatar(),
              const SizedBox(width: 12),

              // User name and date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            review.userName ?? 'Anonymous',
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isOwnReview)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.chineseRed.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'You',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.chineseRed,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(review.createdAt),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.mediumGray,
                      ),
                    ),
                    if (entityName != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 14,
                            color: AppColors.mediumGray,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              entityName!,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.mediumGray,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Rating stars
              const SizedBox(width: 8),
              StarRating(
                rating: review.rating.toDouble(),
                starSize: 16,
                spacing: 2,
              ),
            ],
          ),

          // Comment
          if (review.comment != null && review.comment!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              review.comment!,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.darkGray,
                height: 1.5,
              ),
            ),
          ],

          // Action buttons for own review
          if (isOwnReview && (onEdit != null || onDelete != null)) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onEdit != null)
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.indigoBlue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                if (onDelete != null) ...[
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Delete'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return CircleAvatar(
      radius: 22,
      backgroundColor: AppColors.lightGray,
      child: review.userAvatarUrl != null
          ? ClipOval(
              child: CachedNetworkImage(
                imageUrl: review.userAvatarUrl!,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    const Icon(Icons.person, color: AppColors.mediumGray),
                errorWidget: (context, url, error) =>
                    const Icon(Icons.person, color: AppColors.mediumGray),
              ),
            )
          : Text(
              _getInitials(review.userName),
              style: AppTextStyles.titleMedium.copyWith(
                color: AppColors.mediumGray,
                fontWeight: FontWeight.bold,
              ),
            ),
    );
  }

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays == 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return months == 1 ? '1 month ago' : '$months months ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

/// A list of review cards with optional header
class ReviewsList extends StatelessWidget {
  final List<ReviewModel> reviews;
  final String? currentUserId;
  final void Function(ReviewModel review)? onEditReview;
  final void Function(ReviewModel review)? onDeleteReview;
  final String? Function(String entityId)? getEntityName;
  final bool showEntityName;
  final Widget? emptyWidget;
  final int? maxItems;

  const ReviewsList({
    super.key,
    required this.reviews,
    this.currentUserId,
    this.onEditReview,
    this.onDeleteReview,
    this.getEntityName,
    this.showEntityName = false,
    this.emptyWidget,
    this.maxItems,
  });

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return emptyWidget ?? _buildEmptyState();
    }

    final displayReviews = maxItems != null
        ? reviews.take(maxItems!).toList()
        : reviews;

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: displayReviews.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final review = displayReviews[index];
        final isOwnReview =
            currentUserId != null && review.userId == currentUserId;

        return ReviewCard(
          review: review,
          isOwnReview: isOwnReview,
          onEdit: isOwnReview && onEditReview != null
              ? () => onEditReview!(review)
              : null,
          onDelete: isOwnReview && onDeleteReview != null
              ? () => onDeleteReview!(review)
              : null,
          entityName: showEntityName && getEntityName != null
              ? getEntityName!(review.entityId)
              : null,
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.rate_review_outlined,
              size: 64,
              color: AppColors.mediumGray.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No reviews yet',
              style: AppTextStyles.titleLarge.copyWith(
                color: AppColors.mediumGray,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Be the first to share your experience!',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.mediumGray,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
