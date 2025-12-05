import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/entity_model.dart';
import '../../data/models/review_model.dart';
import '../../data/providers/local_storage_provider.dart';
import '../../data/repositories/review_repository.dart';
import '../../routes/app_routes.dart';
import '../../widgets/common/review_form_bottom_sheet.dart';
import '../../core/theme/app_colors.dart';

/// Controller for Entity Detail Screen
class EntityDetailController extends GetxController {
  final LocalStorageProvider _localStorage = Get.find<LocalStorageProvider>();
  final SupabaseClient _supabase = Supabase.instance.client;
  final ReviewRepository _reviewRepository = ReviewRepository();

  // Entity data
  late EntityModel entity;
  final RxString entityId = ''.obs;

  // Observable states
  final Rx<EntityModel?> entityData = Rx<EntityModel?>(null);
  final RxList<ReviewModel> reviews = <ReviewModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingReviews = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool hasError = false.obs;

  // Review states
  final Rx<ReviewModel?> userReview = Rx<ReviewModel?>(null);
  final RxBool isSubmittingReview = false.obs;

  // Media carousel
  final RxInt currentMediaIndex = 0.obs;

  // Auth helpers
  User? get currentUser => _supabase.auth.currentUser;
  bool get isLoggedIn => currentUser != null;
  bool get isAnonymous => currentUser?.isAnonymous ?? true;
  bool get canReview => isLoggedIn && !isAnonymous;

  @override
  void onInit() {
    super.onInit();
    _initEntity();
  }

  void _initEntity() {
    // Get entity from arguments
    if (Get.arguments is EntityModel) {
      entity = Get.arguments as EntityModel;
      entityId.value = entity.id;
      entityData.value = entity;
    } else {
      // Try to get entity ID from route parameters
      final id = Get.parameters['entityId'];
      if (id != null) {
        entityId.value = id;
        // Try to find entity from cache
        final cachedEntity = _localStorage.getEntityById(id);
        if (cachedEntity != null) {
          entity = cachedEntity;
          entityData.value = cachedEntity;
        }
      }
    }
    _loadEntityDetails();
  }

  /// Load full entity details
  Future<void> _loadEntityDetails() async {
    if (entityId.value.isEmpty) return;

    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';

    try {
      // Fetch entity with media
      final response = await _supabase
          .from('entities')
          .select('''
            *,
            entity_media(*)
          ''')
          .eq('id', entityId.value)
          .single();

      final fetchedEntity = EntityModel.fromJson(response);
      entityData.value = fetchedEntity;
      entity = fetchedEntity;

      // Cache the entity
      await _localStorage.saveEntity(fetchedEntity);

      // Load reviews
      _loadReviews();
    } catch (e) {
      if (entityData.value == null) {
        hasError.value = true;
        errorMessage.value =
            'Failed to load details. Please check your connection.';
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Load reviews for entity
  Future<void> _loadReviews() async {
    isLoadingReviews.value = true;

    try {
      final fetchedReviews = await _reviewRepository.getReviewsForEntity(
        entityId.value,
      );
      reviews.assignAll(fetchedReviews);

      // Check if current user has a review
      if (canReview) {
        userReview.value = fetchedReviews.firstWhereOrNull(
          (r) => r.userId == currentUser!.id,
        );
      }
    } catch (e) {
      // Silently fail - reviews are optional
    } finally {
      isLoadingReviews.value = false;
    }
  }

  /// Refresh entity details
  Future<void> refreshDetails() async {
    await _loadEntityDetails();
  }

  /// Retry loading
  Future<void> retryLoading() async {
    await _loadEntityDetails();
  }

  /// Change media index
  void changeMediaIndex(int index) {
    currentMediaIndex.value = index;
  }

  /// Make phone call
  Future<void> callPhone(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        Get.snackbar(
          'Error',
          'Could not make phone call',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Could not make phone call',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Navigate to login for review
  void goToLoginForReview() {
    Get.toNamed(AppRoutes.login);
  }

  /// Show review form bottom sheet
  void showReviewForm(BuildContext context) {
    if (!canReview) {
      // Show login prompt
      Get.snackbar(
        'Login Required',
        'Please sign in to write a review',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.warning.withValues(alpha: 0.9),
        colorText: AppColors.pureWhite,
        mainButton: TextButton(
          onPressed: () {
            Get.back();
            Get.toNamed(AppRoutes.login);
          },
          child: const Text(
            'Sign In',
            style: TextStyle(color: AppColors.pureWhite),
          ),
        ),
      );
      return;
    }

    ReviewFormBottomSheet.show(
      context: context,
      entityId: entityId.value,
      entityName: entityData.value?.name ?? 'This place',
      existingReview: userReview.value,
      onSubmit: _submitReview,
      onDelete: userReview.value != null ? _deleteReview : null,
    );
  }

  /// Submit a review (create or update)
  Future<void> _submitReview(int rating, String? comment) async {
    isSubmittingReview.value = true;

    try {
      ReviewModel? result;

      if (userReview.value != null) {
        // Update existing review
        result = await _reviewRepository.updateReview(
          reviewId: userReview.value!.id,
          rating: rating,
          comment: comment,
        );
      } else {
        // Create new review
        result = await _reviewRepository.createReview(
          entityId: entityId.value,
          userId: currentUser!.id,
          rating: rating,
          comment: comment,
        );
      }

      if (result != null) {
        userReview.value = result;
        // Reload reviews to get updated list
        await _loadReviews();
      }
    } finally {
      isSubmittingReview.value = false;
    }
  }

  /// Delete user's review
  Future<void> _deleteReview() async {
    if (userReview.value == null) return;

    isSubmittingReview.value = true;

    try {
      final success = await _reviewRepository.deleteReview(
        userReview.value!.id,
      );

      if (success) {
        userReview.value = null;
        // Reload reviews to get updated list
        await _loadReviews();
      }
    } finally {
      isSubmittingReview.value = false;
    }
  }

  /// Edit user's review
  void editReview(BuildContext context, ReviewModel review) {
    if (review.userId != currentUser?.id) return;

    ReviewFormBottomSheet.show(
      context: context,
      entityId: entityId.value,
      entityName: entityData.value?.name ?? 'This place',
      existingReview: review,
      onSubmit: _submitReview,
      onDelete: _deleteReview,
    );
  }

  /// Delete a specific review (for edit/delete buttons on review card)
  Future<void> deleteReviewConfirm(ReviewModel review) async {
    if (review.userId != currentUser?.id) return;

    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Review'),
        content: const Text('Are you sure you want to delete your review?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _deleteReview();
      Get.snackbar(
        'Success',
        'Review deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success.withValues(alpha: 0.9),
        colorText: AppColors.pureWhite,
      );
    }
  }

  /// Calculate average rating
  double get averageRating {
    if (reviews.isEmpty) return entityData.value?.averageRating ?? 0.0;
    final total = reviews.fold(0, (sum, review) => sum + review.rating);
    return total / reviews.length;
  }

  /// Get review count
  int get reviewCount {
    return reviews.isNotEmpty
        ? reviews.length
        : (entityData.value?.reviewCount ?? 0);
  }
}
