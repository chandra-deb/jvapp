import 'package:get/get.dart';
import '../app/data/providers/local_storage_provider.dart';
import '../app/data/repositories/auth_repository.dart';
import '../app/modules/auth/auth_controller.dart';

/// Initial binding that registers global controllers and services
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Local Storage Provider (singleton)
    Get.put<LocalStorageProvider>(LocalStorageProvider(), permanent: true);

    // Auth Repository (singleton)
    Get.put<AuthRepository>(AuthRepository(), permanent: true);

    // Auth Controller (singleton - manages global auth state)
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}
