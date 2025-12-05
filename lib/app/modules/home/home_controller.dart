import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/category_model.dart';
import '../../data/models/entity_model.dart';
import '../../data/providers/local_storage_provider.dart';
import '../../routes/app_routes.dart';

/// Controller for Home Screen
class HomeController extends GetxController {
  final LocalStorageProvider _localStorage = Get.find<LocalStorageProvider>();
  final SupabaseClient _supabase = Supabase.instance.client;

  // Observable states
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<EntityModel> featuredEntities = <EntityModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isRefreshing = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool hasError = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadData();
  }

  /// Load all data (categories and featured entities)
  Future<void> _loadData() async {
    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';

    try {
      // Try to load from cache first
      _loadFromCache();

      // Then fetch from Supabase
      await Future.wait([_fetchCategories(), _fetchFeaturedEntities()]);
    } catch (e) {
      // If network fails but we have cached data, show that
      if (categories.isEmpty) {
        hasError.value = true;
        errorMessage.value =
            'Failed to load data. Please check your connection.';
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Load data from local cache
  void _loadFromCache() {
    final cachedCategories = _localStorage.getCategories();
    if (cachedCategories.isNotEmpty) {
      categories.assignAll(cachedCategories);
    }

    final cachedEntities = _localStorage.getEntities();
    if (cachedEntities.isNotEmpty) {
      // Get featured (first 10) entities
      featuredEntities.assignAll(cachedEntities.take(10).toList());
    }
  }

  /// Fetch categories from Supabase
  Future<void> _fetchCategories() async {
    try {
      final response = await _supabase
          .from('categories')
          .select()
          .order('name', ascending: true);

      final List<CategoryModel> fetchedCategories = (response as List)
          .map((json) => CategoryModel.fromJson(json))
          .toList();

      categories.assignAll(fetchedCategories);

      // Cache the data
      await _localStorage.saveCategories(fetchedCategories);
    } catch (e) {
      // Error will be handled by caller
      rethrow;
    }
  }

  /// Fetch featured entities from Supabase
  Future<void> _fetchFeaturedEntities() async {
    try {
      final response = await _supabase
          .from('entities')
          .select('''
            *,
            entity_media(*)
          ''')
          .order('created_at', ascending: false)
          .limit(10);

      final List<EntityModel> fetchedEntities = (response as List)
          .map((json) => EntityModel.fromJson(json))
          .toList();

      featuredEntities.assignAll(fetchedEntities);

      // Cache the data
      await _localStorage.saveEntities(fetchedEntities);
    } catch (e) {
      // Error will be handled by caller
      rethrow;
    }
  }

  /// Refresh data (pull to refresh)
  Future<void> refreshData() async {
    isRefreshing.value = true;
    hasError.value = false;

    try {
      await Future.wait([_fetchCategories(), _fetchFeaturedEntities()]);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to refresh. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isRefreshing.value = false;
    }
  }

  /// Retry loading data
  Future<void> retryLoading() async {
    await _loadData();
  }

  /// Navigate to category list
  void goToCategory(CategoryModel category) {
    Get.toNamed(AppRoutes.categoryListRoute(category.id), arguments: category);
  }

  /// Navigate to entity detail
  void goToEntityDetail(EntityModel entity) {
    Get.toNamed(AppRoutes.entityDetailRoute(entity.id), arguments: entity);
  }

  /// Navigate to search screen
  void goToSearch() {
    Get.toNamed(AppRoutes.search);
  }

  /// Navigate to profile screen
  void goToProfile() {
    Get.toNamed(AppRoutes.profile);
  }
}
