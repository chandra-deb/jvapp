import 'package:get/get.dart';
import '../auth/auth_controller.dart';
import '../../routes/app_routes.dart';

/// Controller for Profile Page
class ProfileController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  // Observable state
  final RxBool isLoading = false.obs;

  /// Navigate to login page
  void navigateToLogin() {
    Get.toNamed(AppRoutes.login);
  }

  /// Navigate to sign up (with sign up mode)
  void navigateToSignUp() {
    Get.toNamed(AppRoutes.login, arguments: {'signUp': true});
  }

  /// Navigate to my reviews (placeholder - will be implemented in Phase 4)
  void navigateToMyReviews() {
    Get.snackbar(
      'Coming Soon',
      'My Reviews feature will be available soon!',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Navigate to admin dashboard
  void navigateToAdminDashboard() {
    Get.toNamed(AppRoutes.adminDashboard);
  }

  /// Sign out
  Future<void> signOut() async {
    await _authController.signOut();
  }

  /// Update profile
  Future<void> updateProfile({String? fullName}) async {
    if (fullName != null && fullName.isNotEmpty) {
      await _authController.updateProfile(fullName: fullName);
    }
  }
}
