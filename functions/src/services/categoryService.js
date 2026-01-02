/**
 * Category Service
 * Handles category-related database operations
 */

const admin = require("firebase-admin");
const db = admin.firestore();

const COLLECTION = "categories";

class CategoryService {
  /**
   * Get all categories
   */
  static async getAll() {
    const snapshot = await db.collection(COLLECTION)
        .orderBy("order", "asc")
        .get();

    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Get categories with images
   */
  static async getWithImages() {
    const snapshot = await db.collection(COLLECTION)
        .where("hasImage", "==", true)
        .orderBy("order", "asc")
        .get();

    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Get a single category by ID
   */
  static async getById(categoryId) {
    const doc = await db.collection(COLLECTION).doc(categoryId).get();
    if (!doc.exists) {
      return null;
    }
    return {id: doc.id, ...doc.data()};
  }

  /**
   * Get subcategories
   */
  static async getSubcategories(parentId) {
    const snapshot = await db.collection(COLLECTION)
        .where("parentId", "==", parentId)
        .orderBy("order", "asc")
        .get();

    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Create a category (admin only)
   */
  static async create(categoryData) {
    const docRef = await db.collection(COLLECTION).add({
      ...categoryData,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return {id: docRef.id};
  }

  /**
   * Update a category (admin only)
   */
  static async update(categoryId, updateData) {
    await db.collection(COLLECTION).doc(categoryId).update({
      ...updateData,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return {id: categoryId};
  }

  /**
   * Delete a category (admin only)
   */
  static async delete(categoryId) {
    await db.collection(COLLECTION).doc(categoryId).delete();
    return {success: true};
  }
}

module.exports = CategoryService;

