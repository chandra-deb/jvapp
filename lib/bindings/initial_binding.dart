import 'package:get/get.dart';
import '../app/data/providers/local_storage_provider.dart';

/// Initial binding that registers global controllers and services
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Local Storage Provider (singleton)
    Get.put<LocalStorageProvider>(LocalStorageProvider(), permanent: true);

    // Add more global services here as needed:
    // - AuthController
    // - ConnectivityService
    // - etc.
  }
}
