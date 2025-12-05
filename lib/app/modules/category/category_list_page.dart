import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/cards/entity_card.dart';
import '../../widgets/common/shimmer_loading.dart';
import 'category_list_controller.dart';

/// Category List Screen - shows entities in a category
class CategoryListPage extends GetView<CategoryListController> {
  const CategoryListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: Obx(() {
        // Show loading
        if (controller.isLoading.value && controller.entities.isEmpty) {
          return _buildLoadingView();
        }

        // Show error
        if (controller.hasError.value && controller.entities.isEmpty) {
          return _buildErrorView();
        }

        return CustomScrollView(
          slivers: [
            // App Bar
            _buildSliverAppBar(),

            // Sort bar
            _buildSortBar(),

            // Entity list or empty state
            controller.entities.isEmpty
                ? _buildEmptyState()
                : _buildEntityList(),

            // Bottom padding
            const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
          ],
        );
      }),
    );
  }

  /// Build sliver app bar with category info
  Widget _buildSliverAppBar() {
    // Parse category color
    Color categoryColor;
    try {
      String hex = controller.category.color.replaceAll('#', '');
      if (hex.length == 6) hex = 'FF$hex';
      categoryColor = Color(int.parse(hex, radix: 16));
    } catch (e) {
      categoryColor = AppColors.chineseRed;
    }

    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      backgroundColor: categoryColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: AppColors.warmCream),
        onPressed: () => Get.back(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 16),
        title: Text(
          controller.category.name,
          style: AppTextStyles.headlineMedium.copyWith(
            color: AppColors.pureWhite,
            fontSize: 18,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Background gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [categoryColor, categoryColor.withValues(alpha: 0.8)],
                ),
              ),
            ),
            // Decorative pattern
            Positioned(
              right: -50,
              top: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: AppColors.pureWhite.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: -30,
              bottom: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.pureWhite.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // Entity count badge
            Positioned(
              right: 16,
              bottom: 50,
              child: Obx(
                () => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pureWhite.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${controller.entities.length} places',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: AppColors.warmCream),
          onPressed: controller.refreshEntities,
          tooltip: 'Refresh',
        ),
      ],
    );
  }

  /// Build sort bar
  Widget _buildSortBar() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Text(
              'Sort by:',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.mediumGray,
              ),
            ),
            const SizedBox(width: 12),
            _buildSortChip('Name', 'name'),
            const SizedBox(width: 8),
            _buildSortChip('Rating', 'rating'),
            const SizedBox(width: 8),
            _buildSortChip('New', 'created_at'),
          ],
        ),
      ),
    );
  }

  Widget _buildSortChip(String label, String value) {
    return Obx(() {
      final isSelected = controller.sortBy.value == value;
      return GestureDetector(
        onTap: () => controller.changeSortBy(value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.chineseRed : AppColors.pureWhite,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppColors.chineseRed : AppColors.lightGray,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: isSelected ? AppColors.pureWhite : AppColors.darkGray,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 4),
                Icon(
                  controller.sortAscending.value
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                  size: 14,
                  color: AppColors.pureWhite,
                ),
              ],
            ],
          ),
        ),
      );
    });
  }

  /// Build entity list
  Widget _buildEntityList() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: Obx(
        () => SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final entity = controller.entities[index];
            return EntityCard(
              entity: entity,
              onTap: () => controller.goToEntityDetail(entity),
            );
          }, childCount: controller.entities.length),
        ),
      ),
    );
  }

  /// Build empty state
  Widget _buildEmptyState() {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 80,
                color: AppColors.mediumGray.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 24),
              Text(
                'No Places Found',
                style: AppTextStyles.headlineMedium.copyWith(
                  color: AppColors.darkGray,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'There are no places in this category yet.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.mediumGray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build loading view
  Widget _buildLoadingView() {
    return const SafeArea(child: ShimmerLoading());
  }

  /// Build error view
  Widget _buildErrorView() {
    return SafeArea(
      child: Center(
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
              Obx(
                () => Text(
                  controller.errorMessage.value,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.mediumGray,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: controller.retryLoading,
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
      ),
    );
  }
}
