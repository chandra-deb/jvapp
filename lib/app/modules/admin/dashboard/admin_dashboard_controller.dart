import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/entity_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../routes/app_routes.dart';

/// Controller for Admin Dashboard
class AdminDashboardController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  // Stats
  final RxInt categoryCount = 0.obs;
  final RxInt entityCount = 0.obs;
  final RxInt reviewCount = 0.obs;
  final RxInt userCount = 0.obs;

  // Recent entities
  final RxList<EntityModel> recentEntities = <EntityModel>[].obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;

  // Loading states
  final RxBool isLoading = true.obs;
  final RxBool isRefreshing = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadDashboardData();
  }

  /// Load all dashboard data
  Future<void> _loadDashboardData() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      await Future.wait([
        _fetchStats(),
        _fetchRecentEntities(),
        _fetchCategories(),
      ]);
    } catch (e) {
      errorMessage.value = 'Failed to load dashboard data: $e';
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch dashboard statistics
  Future<void> _fetchStats() async {
    try {
      // Get category count
      final categoriesResponse = await _supabase
          .from('categories')
          .select('id')
          .count(CountOption.exact);
      categoryCount.value = categoriesResponse.count;

      // Get entity count
      final entitiesResponse = await _supabase
          .from('entities')
          .select('id')
          .count(CountOption.exact);
      entityCount.value = entitiesResponse.count;

      // Get review count
      final reviewsResponse = await _supabase
          .from('reviews')
          .select('id')
          .count(CountOption.exact);
      reviewCount.value = reviewsResponse.count;

      // Get user count
      final usersResponse = await _supabase
          .from('profiles')
          .select('id')
          .count(CountOption.exact);
      userCount.value = usersResponse.count;
    } catch (e) {
      print('Error fetching stats: $e');
      rethrow;
    }
  }

  /// Fetch recent entities
  Future<void> _fetchRecentEntities() async {
    try {
      final response = await _supabase
          .from('entities')
          .select('''
            *,
            entity_media(*)
          ''')
          .order('created_at', ascending: false)
          .limit(5);

      recentEntities.assignAll(
        (response as List).map((json) => EntityModel.fromJson(json)).toList(),
      );
    } catch (e) {
      print('Error fetching recent entities: $e');
      rethrow;
    }
  }

  /// Fetch all categories
  Future<void> _fetchCategories() async {
    try {
      final response = await _supabase
          .from('categories')
          .select()
          .order('name', ascending: true);

      categories.assignAll(
        (response as List).map((json) => CategoryModel.fromJson(json)).toList(),
      );
    } catch (e) {
      print('Error fetching categories: $e');
      rethrow;
    }
  }

  /// Refresh dashboard data
  Future<void> refreshData() async {
    isRefreshing.value = true;
    try {
      await Future.wait([
        _fetchStats(),
        _fetchRecentEntities(),
        _fetchCategories(),
      ]);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to refresh data',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isRefreshing.value = false;
    }
  }

  /// Navigate to add new category
  void goToAddCategory() {
    Get.toNamed(AppRoutes.categoryForm);
  }

  /// Navigate to edit category
  void goToEditCategory(CategoryModel category) {
    Get.toNamed(AppRoutes.categoryForm, arguments: category);
  }

  /// Navigate to add new entity
  void goToAddEntity() {
    Get.toNamed(AppRoutes.entityForm);
  }

  /// Navigate to edit entity
  void goToEditEntity(EntityModel entity) {
    Get.toNamed(AppRoutes.entityForm, arguments: entity);
  }

  /// Navigate to entity detail
  void goToEntityDetail(EntityModel entity) {
    Get.toNamed(AppRoutes.entityDetailRoute(entity.id), arguments: entity);
  }

  /// Delete category with confirmation
  Future<void> deleteCategory(CategoryModel category) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
          'Are you sure you want to delete "${category.name}"? '
          'This will also delete all entities in this category.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _supabase.from('categories').delete().eq('id', category.id);
        categories.remove(category);
        categoryCount.value--;
        Get.snackbar(
          'Success',
          'Category deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to delete category: $e',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  /// Delete entity with confirmation
  Future<void> deleteEntity(EntityModel entity) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Entity'),
        content: Text('Are you sure you want to delete "${entity.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _supabase.from('entities').delete().eq('id', entity.id);
        recentEntities.remove(entity);
        entityCount.value--;
        Get.snackbar(
          'Success',
          'Entity deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to delete entity: $e',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  /// Sign out admin
  Future<void> signOut() async {
    await _authRepository.signOut();
    Get.offAllNamed(AppRoutes.home);
  }
}
