import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_routes.dart';

// Import page placeholders (will be created later)
// import '../modules/splash/splash_page.dart';
// import '../modules/splash/splash_binding.dart';
// import '../modules/home/home_page.dart';
// import '../modules/home/home_binding.dart';
// ... etc

/// Page configurations for GetX routing
class AppPages {
  AppPages._();

  static const initial = AppRoutes.splash;

  static final List<GetPage> pages = [
    // Splash Screen
    GetPage(
      name: AppRoutes.splash,
      page: () => const _PlaceholderPage(title: 'Splash'),
      // binding: SplashBinding(),
      transition: Transition.fade,
    ),

    // Home Screen
    GetPage(
      name: AppRoutes.home,
      page: () => const _PlaceholderPage(title: 'Home'),
      // binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),

    // Category List Screen
    GetPage(
      name: AppRoutes.categoryList,
      page: () => const _PlaceholderPage(title: 'Category'),
      // binding: CategoryListBinding(),
      transition: Transition.rightToLeft,
    ),

    // Entity Detail Screen
    GetPage(
      name: AppRoutes.entityDetail,
      page: () => const _PlaceholderPage(title: 'Entity Detail'),
      // binding: EntityDetailBinding(),
      transition: Transition.rightToLeft,
    ),

    // Search Screen
    GetPage(
      name: AppRoutes.search,
      page: () => const _PlaceholderPage(title: 'Search'),
      // binding: SearchBinding(),
      transition: Transition.downToUp,
    ),

    // Login Screen
    GetPage(
      name: AppRoutes.login,
      page: () => const _PlaceholderPage(title: 'Login'),
      // binding: LoginBinding(),
      transition: Transition.fadeIn,
    ),

    // Profile Screen
    GetPage(
      name: AppRoutes.profile,
      page: () => const _PlaceholderPage(title: 'Profile'),
      // binding: ProfileBinding(),
      transition: Transition.rightToLeft,
    ),

    // Admin Dashboard
    GetPage(
      name: AppRoutes.adminDashboard,
      page: () => const _PlaceholderPage(title: 'Admin Dashboard'),
      // binding: AdminDashboardBinding(),
      transition: Transition.rightToLeft,
    ),

    // Category Form (Add/Edit)
    GetPage(
      name: AppRoutes.categoryForm,
      page: () => const _PlaceholderPage(title: 'Category Form'),
      // binding: CategoryFormBinding(),
      transition: Transition.rightToLeft,
    ),

    // Entity Form (Add/Edit)
    GetPage(
      name: AppRoutes.entityForm,
      page: () => const _PlaceholderPage(title: 'Entity Form'),
      // binding: EntityFormBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}

/// Temporary placeholder page until actual pages are created
class _PlaceholderPage extends StatelessWidget {
  final String title;

  const _PlaceholderPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title\n(Coming Soon)',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}
