import 'package:expandly/models/product_model.dart';
import 'package:expandly/services/backend_api_service.dart';

class FavoriteService {
  static Future<List<BusinessModel>> getMyFavorites() async {
    final response = await BackendApiService.getClient('/client/favorites');
    return (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .where((item) => item['business'] is Map)
        .map((item) => BusinessModel.fromMap(
              Map<String, dynamic>.from(item['business'] as Map),
              (item['business'] as Map)['id']?.toString() ?? '',
            ))
        .toList();
  }

  static Future<void> addFavorite(String businessId) async {
    await BackendApiService.postClient(
      '/client/favorites',
      body: {'businessId': businessId},
    );
  }

  static Future<void> removeFavorite(String businessId) async {
    await BackendApiService.deleteClient('/client/favorites/$businessId');
  }

  static Future<bool> isFavorite(String businessId) async {
    final favorites = await getMyFavorites();
    return favorites.any((item) => item.id == businessId);
  }
}
