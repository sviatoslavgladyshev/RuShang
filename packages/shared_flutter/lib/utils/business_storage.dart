import 'package:expandly/models/product_model.dart';

// Simple storage for published businesses
// In a real app, this would be stored in a database
class BusinessStorage {
  static final List<BusinessModel> _publishedBusinesses = [];

  static void addBusiness(BusinessModel business) {
    _publishedBusinesses.add(business);
  }

  static List<BusinessModel> getPublishedBusinesses() {
    return _publishedBusinesses;
  }

  static void removeBusiness(BusinessModel business) {
    _publishedBusinesses.remove(business);
  }

  static void clearAll() {
    _publishedBusinesses.clear();
  }
}
