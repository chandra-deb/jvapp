import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/entity_model.dart';

/// Entity card widget for list display
class EntityCard extends StatelessWidget {
  final EntityModel entity;
  final VoidCallback onTap;
  final bool isCompact;

  const EntityCard({
    super.key,
    required this.entity,
    required this.onTap,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return _buildCompactCard();
    }
    return _buildFullCard();
  }

  Widget _buildFullCard() {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: SizedBox(
                height: 160,
                width: double.infinity,
                child: entity.primaryImageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: entity.primaryImageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.lightGray,
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.chineseRed,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) =>
                            _buildPlaceholder(),
                      )
                    : _buildPlaceholder(),
              ),
            ),

            // Content section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and rating row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entity.name,
                          style: AppTextStyles.titleLarge.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (entity.averageRating != null) ...[
                        const Icon(
                          Icons.star,
                          size: 18,
                          color: AppColors.imperialGold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          entity.averageRating!.toStringAsFixed(1),
                          style: AppTextStyles.labelLarge.copyWith(
                            color: AppColors.darkGray,
                          ),
                        ),
                      ],
                    ],
                  ),

                  // Description
                  if (entity.description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      entity.description!,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.mediumGray,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  // Address
                  if (entity.address != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: AppColors.chineseRed,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            entity.address!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.mediumGray,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],

                  // Opening hours
                  if (entity.openingHours != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_outlined,
                          size: 16,
                          color: AppColors.jadeGreen,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          entity.openingHours!,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.mediumGray,
                          ),
                        ),
                      ],
                    ),
                  ],

                  // Phone indicator
                  if (entity.phoneNumbers.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          size: 16,
                          color: AppColors.indigoBlue,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${entity.phoneNumbers.length} contact number${entity.phoneNumbers.length > 1 ? 's' : ''}',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.mediumGray,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactCard() {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 70,
                height: 70,
                child: entity.primaryImageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: entity.primaryImageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            Container(color: AppColors.lightGray),
                        errorWidget: (context, url, error) =>
                            _buildPlaceholderSmall(),
                      )
                    : _buildPlaceholderSmall(),
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entity.name,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (entity.address != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      entity.address!,
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (entity.averageRating != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 14,
                          color: AppColors.imperialGold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          entity.averageRating!.toStringAsFixed(1),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.darkGray,
                          ),
                        ),
                        if (entity.reviewCount != null) ...[
                          Text(
                            ' (${entity.reviewCount})',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.mediumGray,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Arrow indicator
            const Icon(Icons.chevron_right, color: AppColors.mediumGray),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.lightGray,
      child: const Center(
        child: Icon(Icons.place, size: 48, color: AppColors.mediumGray),
      ),
    );
  }

  Widget _buildPlaceholderSmall() {
    return Container(
      color: AppColors.lightGray,
      child: const Center(
        child: Icon(Icons.place, size: 24, color: AppColors.mediumGray),
      ),
    );
  }
}
