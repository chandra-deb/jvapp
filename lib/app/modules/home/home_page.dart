import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/entity_model.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/cards/category_card.dart';
import 'home_controller.dart';

/// Home Screen with category grid and featured places
class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.categories.isEmpty) {
            return const _LoadingView();
          }

          if (controller.hasError.value && controller.categories.isEmpty) {
            return _ErrorView(
              message: controller.errorMessage.value,
              onRetry: controller.retryLoading,
            );
          }

          return RefreshIndicator(
            onRefresh: controller.refreshData,
            color: AppColors.chineseRed,
            child: CustomScrollView(
              slivers: [
                // Custom App Bar
                _buildSliverAppBar(),

                // Featured Places Section
                if (controller.featuredEntities.isNotEmpty) ...[
                  _buildSectionHeader('Featured Places', '精选地点'),
                  _buildFeaturedPlaces(),
                ],

                // Categories Section
                _buildSectionHeader('Categories', '分类'),
                _buildCategoryGrid(),

                // Bottom padding
                const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
              ],
            ),
          );
        }),
      ),
    );
  }

  /// Build custom sliver app bar
  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      backgroundColor: AppColors.chineseRed,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.warmCream,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.temple_buddhist,
                color: AppColors.chineseRed,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '村庄探索',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.imperialGold,
                  ),
                ),
                Text(
                  'Village Explorer',
                  style: TextStyle(fontSize: 10, color: AppColors.warmCream),
                ),
              ],
            ),
          ],
        ),
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: AppColors.warmCream),
          onPressed: controller.goToSearch,
          tooltip: 'Search',
        ),
        IconButton(
          icon: const Icon(Icons.person_outline, color: AppColors.warmCream),
          onPressed: controller.goToProfile,
          tooltip: 'Profile',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  /// Build section header
  Widget _buildSectionHeader(String title, String chineseTitle) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.chineseRed,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.headlineMedium),
                Text(
                  chineseTitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.mediumGray,
                  ),
                ),
              ],
            ),
            const Spacer(),
            if (title == 'Featured Places')
              TextButton(
                onPressed: () {
                  // TODO: Navigate to all featured
                },
                child: Text(
                  'See All',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.chineseRed,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Build featured places horizontal scroll
  Widget _buildFeaturedPlaces() {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 220,
        child: Obx(
          () => ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: controller.featuredEntities.length,
            itemBuilder: (context, index) {
              final entity = controller.featuredEntities[index];
              return Padding(
                padding: EdgeInsets.only(
                  right: index < controller.featuredEntities.length - 1
                      ? 16
                      : 0,
                ),
                child: FeaturedEntityCard(
                  entity: entity,
                  onTap: () => controller.goToEntityDetail(entity),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Build category grid (2 columns)
  Widget _buildCategoryGrid() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: Obx(
        () => SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.2,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            final category = controller.categories[index];
            return CategoryCard(
              category: category,
              onTap: () => controller.goToCategory(category),
            );
          }, childCount: controller.categories.length),
        ),
      ),
    );
  }
}

/// Loading view with shimmer effect
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const ShimmerLoading();
  }
}

/// Error view with retry button
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 80,
              color: AppColors.mediumGray.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'Oops!',
              style: AppTextStyles.headlineLarge.copyWith(
                color: AppColors.chineseRed,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.mediumGray,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.chineseRed,
                foregroundColor: AppColors.warmCream,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Featured entity card widget for horizontal scroll
class FeaturedEntityCard extends StatelessWidget {
  final EntityModel entity;
  final VoidCallback onTap;

  const FeaturedEntityCard({
    super.key,
    required this.entity,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 280,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image
              entity.primaryImageUrl != null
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
                      errorWidget: (context, url, error) => Container(
                        color: AppColors.lightGray,
                        child: const Icon(
                          Icons.image_not_supported,
                          color: AppColors.mediumGray,
                        ),
                      ),
                    )
                  : Container(
                      color: AppColors.lightGray,
                      child: const Icon(
                        Icons.place,
                        size: 48,
                        color: AppColors.mediumGray,
                      ),
                    ),

              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                    stops: const [0.5, 1.0],
                  ),
                ),
              ),

              // Content
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entity.name,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: AppColors.pureWhite,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (entity.address != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 14,
                            color: AppColors.imperialGold,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              entity.address!,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.warmCream,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (entity.averageRating != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 16,
                            color: AppColors.imperialGold,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            entity.averageRating!.toStringAsFixed(1),
                            style: AppTextStyles.labelMedium.copyWith(
                              color: AppColors.imperialGold,
                            ),
                          ),
                          if (entity.reviewCount != null) ...[
                            const SizedBox(width: 4),
                            Text(
                              '(${entity.reviewCount})',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.warmCream,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
