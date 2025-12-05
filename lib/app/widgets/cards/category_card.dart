import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/category_model.dart';

/// Category card widget for grid display
class CategoryCard extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;

  const CategoryCard({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Parse color from hex string
    final Color categoryColor = _parseColor(category.color);

    return GestureDetector(
      onTap: onTap,
      child: Container(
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
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image or gradient
              if (category.imageUrl != null)
                CachedNetworkImage(
                  imageUrl: category.imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          categoryColor.withValues(alpha: 0.3),
                          categoryColor.withValues(alpha: 0.6),
                        ],
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) =>
                      _buildGradientBackground(categoryColor),
                )
              else
                _buildGradientBackground(categoryColor),

              // Overlay gradient
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.4),
                    ],
                    stops: const [0.3, 1.0],
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon container
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.pureWhite.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getIconData(category.iconName),
                        color: categoryColor,
                        size: 24,
                      ),
                    ),
                    const Spacer(),
                    // Category name
                    Text(
                      category.name,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: AppColors.pureWhite,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            offset: const Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Decorative corner accent
              Positioned(
                top: -20,
                right: -20,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGradientBackground(Color color) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.6), color.withValues(alpha: 0.9)],
        ),
      ),
    );
  }

  Color _parseColor(String colorString) {
    try {
      // Remove # if present and parse hex
      String hex = colorString.replaceAll('#', '');
      if (hex.length == 6) {
        hex = 'FF$hex'; // Add alpha if not present
      }
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      return AppColors.chineseRed; // Default fallback
    }
  }

  IconData _getIconData(String iconName) {
    // Map common icon names to Material Icons
    final Map<String, IconData> iconMap = {
      'restaurant': Icons.restaurant,
      'food': Icons.restaurant,
      'hotel': Icons.hotel,
      'lodging': Icons.hotel,
      'store': Icons.store,
      'shop': Icons.store,
      'shopping': Icons.shopping_bag,
      'temple': Icons.temple_buddhist,
      'worship': Icons.temple_buddhist,
      'park': Icons.park,
      'nature': Icons.park,
      'medical': Icons.local_hospital,
      'hospital': Icons.local_hospital,
      'school': Icons.school,
      'education': Icons.school,
      'entertainment': Icons.movie,
      'movie': Icons.movie,
      'sports': Icons.sports,
      'gym': Icons.fitness_center,
      'bank': Icons.account_balance,
      'atm': Icons.atm,
      'gas': Icons.local_gas_station,
      'fuel': Icons.local_gas_station,
      'parking': Icons.local_parking,
      'cafe': Icons.local_cafe,
      'coffee': Icons.local_cafe,
      'bar': Icons.local_bar,
      'pharmacy': Icons.local_pharmacy,
      'library': Icons.local_library,
      'post': Icons.local_post_office,
      'police': Icons.local_police,
      'fire': Icons.local_fire_department,
      'airport': Icons.local_airport,
      'taxi': Icons.local_taxi,
      'bus': Icons.directions_bus,
      'train': Icons.train,
      'attraction': Icons.attractions,
      'landmark': Icons.flag,
      'beach': Icons.beach_access,
      'pool': Icons.pool,
      'spa': Icons.spa,
      'salon': Icons.content_cut,
      'laundry': Icons.local_laundry_service,
      'car': Icons.directions_car,
      'repair': Icons.build,
      'service': Icons.miscellaneous_services,
      'government': Icons.account_balance,
      'office': Icons.business,
      'home': Icons.home,
      'apartment': Icons.apartment,
      'place': Icons.place,
      'default': Icons.category,
    };

    final String key = iconName.toLowerCase();
    return iconMap[key] ?? Icons.category;
  }
}
