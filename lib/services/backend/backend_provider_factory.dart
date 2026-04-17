import 'package:expandly/services/backend/storage_provider.dart';
import 'package:expandly/services/backend/backend_api_storage_provider.dart';
import 'package:expandly/services/region_service.dart';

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

    // Firebase storage is removed. Always use the backend API provider.
    switch (provider) {
      case BackendProvider.alibabaCloud:
      case BackendProvider.firebase:
      default:
        _storageProvider = BackendApiStorageProvider();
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

