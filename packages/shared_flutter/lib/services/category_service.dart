import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expandly/models/category_model.dart';

class CategoryService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _categoriesCollection = 'categories';

  /// Fetch all categories from Firebase
  /// Returns empty list if no categories found or on error
  static Future<List<CategoryModel>> getCategories() async {
    try {
      final snapshot = await _firestore
          .collection(_categoriesCollection)
          .orderBy('order', descending: false)
          .get();

      if (snapshot.docs.isEmpty) {
        return [];
      }

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return CategoryModel.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      debugPrint('Error fetching categories: $e');
      // Return empty list on error - app will fall back to hardcoded data if needed
      return [];
    }
  }

  /// Fetch categories with images (for home page)
  static Future<List<CategoryModel>> getCategoriesWithImage() async {
    try {
      final snapshot = await _firestore
          .collection(_categoriesCollection)
          .where('hasImage', isEqualTo: true)
          .orderBy('order', descending: false)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return CategoryModel.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      debugPrint('Error fetching categories with image: $e');
      return [];
    }
  }

  /// Fetch a single category by ID
  static Future<CategoryModel?> getCategoryById(String categoryId) async {
    try {
      final doc = await _firestore
          .collection(_categoriesCollection)
          .doc(categoryId)
          .get();

      if (doc.exists) {
        return CategoryModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching category: $e');
      return null;
    }
  }

  /// Fetch subcategories for a parent category
  static Future<List<CategoryModel>> getSubCategories(String parentId) async {
    try {
      final snapshot = await _firestore
          .collection(_categoriesCollection)
          .where('parentId', isEqualTo: parentId)
          .orderBy('order', descending: false)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return CategoryModel.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      debugPrint('Error fetching subcategories: $e');
      return [];
    }
  }
}

