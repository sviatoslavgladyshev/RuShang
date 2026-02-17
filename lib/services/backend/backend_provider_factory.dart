import 'package:shop/services/backend/storage_provider.dart';
import 'package:shop/services/backend/firebase_storage_provider.dart';
import 'package:shop/services/backend/alibaba_oss_provider.dart';
import 'package:shop/services/backend/backend_api_storage_provider.dart';
import 'package:shop/services/region_service.dart';

/// Factory class to get the appropriate backend provider
class BackendProviderFactory {
  static StorageProvider? _storageProvider;
  static BackendProvider? _currentProvider;

  /// Get the storage provider based on current region
  static Future<StorageProvider> getStorageProvider() async {
    final provider = await RegionService.getCurrentBackendProvider();
    
    // Return cached provider if it's the same
    if (_storageProvider != null && _currentProvider == provider) {
      return _storageProvider!;
    }

    // Create new provider based on region
    switch (provider) {
      case BackendProvider.alibabaCloud:
        // Use backend API for uploads in Alibaba region (server-side OSS)
        _storageProvider = BackendApiStorageProvider();
        break;
      case BackendProvider.firebase:
      default:
        _storageProvider = FirebaseStorageProvider();
        break;
    }

    _currentProvider = provider;
    return _storageProvider!;
  }

  /// Force refresh the provider (useful when region changes)
  static Future<void> refreshProvider() async {
    _storageProvider = null;
    _currentProvider = null;
    await getStorageProvider();
  }

  /// Get current provider type
  static Future<BackendProvider> getCurrentProviderType() async {
    return await RegionService.getCurrentBackendProvider();
  }
}

