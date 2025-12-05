import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/category_model.dart';
import '../../data/models/entity_model.dart';
import '../../data/providers/local_storage_provider.dart';
import '../../routes/app_routes.dart';

/// Controller for Category List Screen
class CategoryListController extends GetxController {
  final LocalStorageProvider _localStorage = Get.find<LocalStorageProvider>();
  final SupabaseClient _supabase = Supabase.instance.client;

  // Category passed as argument
  late CategoryModel category;
  final RxString categoryId = ''.obs;

  // Observable states
  final RxList<EntityModel> entities = <EntityModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isRefreshing = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool hasError = false.obs;

  // Sort options
  final RxString sortBy = 'name'.obs;
  final RxBool sortAscending = true.obs;

  @override
  void onInit() {
    super.onInit();
    _initCategory();
  }

  void _initCategory() {
    // Get category from arguments
    if (Get.arguments is CategoryModel) {
      category = Get.arguments as CategoryModel;
      categoryId.value = category.id;
    } else {
      // Try to get category ID from route parameters
      final id = Get.parameters['categoryId'];
      if (id != null) {
        categoryId.value = id;
        // Try to find category from cache
        final cachedCategory = _localStorage.getCategoryById(id);
        if (cachedCategory != null) {
          category = cachedCategory;
        } else {
          // Create a placeholder category
          category = CategoryModel(
            id: id,
            name: 'Category',
            iconName: 'category',
            color: '#C41E3A',
            createdAt: DateTime.now(),
          );
        }
      }
    }
    _loadEntities();
  }

  /// Load entities for this category
  Future<void> _loadEntities() async {
    if (categoryId.value.isEmpty) return;

    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';

    try {
      // Load from cache first
      _loadFromCache();

      // Fetch from Supabase
      await _fetchEntities();
    } catch (e) {
      if (entities.isEmpty) {
        hasError.value = true;
        errorMessage.value =
            'Failed to load places. Please check your connection.';
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Load entities from cache
  void _loadFromCache() {
    final cachedEntities = _localStorage.getEntities();
    final categoryEntities = cachedEntities
        .where((e) => e.categoryId == categoryId.value)
        .toList();
    if (categoryEntities.isNotEmpty) {
      entities.assignAll(categoryEntities);
      _sortEntities();
    }
  }

  /// Fetch entities from Supabase
  Future<void> _fetchEntities() async {
    try {
      final response = await _supabase
          .from('entities')
          .select('''
            *,
            entity_media(*)
          ''')
          .eq('category_id', categoryId.value)
          .order(sortBy.value, ascending: sortAscending.value);

      final List<EntityModel> fetchedEntities = (response as List)
          .map((json) => EntityModel.fromJson(json))
          .toList();

      entities.assignAll(fetchedEntities);

      // Cache the entities
      await _localStorage.saveEntities(fetchedEntities);
    } catch (e) {
      rethrow;
    }
  }

  /// Refresh entities
  Future<void> refreshEntities() async {
    isRefreshing.value = true;
    hasError.value = false;

    try {
      await _fetchEntities();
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

  /// Retry loading
  Future<void> retryLoading() async {
    await _loadEntities();
  }

  /// Sort entities
  void _sortEntities() {
    final sorted = List<EntityModel>.from(entities);
    switch (sortBy.value) {
      case 'name':
        sorted.sort(
          (a, b) => sortAscending.value
              ? a.name.compareTo(b.name)
              : b.name.compareTo(a.name),
        );
        break;
      case 'rating':
        sorted.sort((a, b) {
          final ratingA = a.averageRating ?? 0.0;
          final ratingB = b.averageRating ?? 0.0;
          return sortAscending.value
              ? ratingA.compareTo(ratingB)
              : ratingB.compareTo(ratingA);
        });
        break;
      case 'created_at':
        sorted.sort(
          (a, b) => sortAscending.value
              ? a.createdAt.compareTo(b.createdAt)
              : b.createdAt.compareTo(a.createdAt),
        );
        break;
    }
    entities.assignAll(sorted);
  }

  /// Change sort option
  void changeSortBy(String value) {
    if (sortBy.value == value) {
      sortAscending.value = !sortAscending.value;
    } else {
      sortBy.value = value;
      sortAscending.value = true;
    }
    _sortEntities();
  }

  /// Navigate to entity detail
  void goToEntityDetail(EntityModel entity) {
    Get.toNamed(AppRoutes.entityDetailRoute(entity.id), arguments: entity);
  }
}
