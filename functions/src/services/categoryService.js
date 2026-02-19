/**
 * Category Service
 * Handles category-related database operations
 * NOTE: This service uses Firebase Firestore and is NOT available in Alibaba Cloud deployment
 */

// Lazy-load Firebase only when needed (for Alibaba Cloud compatibility)
let admin, db;

function getFirebase() {
  if (!admin) {
    try {
      admin = require("firebase-admin");
      if (!admin.apps || admin.apps.length === 0) {
        try {
          admin.initializeApp();
        } catch (initError) {
          admin = null;
          db = null;
          throw new Error("Firebase not configured - services not available in Alibaba Cloud deployment");
        }
      }
      if (admin) {
        db = admin.firestore();
      }
    } catch (e) {
      admin = null;
      db = null;
      throw new Error("Firebase services not available in Alibaba Cloud deployment");
    }
  }
  if (!admin || !db) {
    throw new Error("Firebase services not available in Alibaba Cloud deployment");
  }
  return { admin, db };
}

const COLLECTION = "categories";

class CategoryService {
  /**
   * Get all categories
   */
  static async getAll() {
    const { db } = getFirebase();
    const snapshot = await db.collection(COLLECTION)
        .orderBy("order", "asc")
        .get();

    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Get categories with images
   */
  static async getWithImages() {
    const { db } = getFirebase();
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
    const { db } = getFirebase();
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
    const { db } = getFirebase();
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
    const { admin, db } = getFirebase();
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
    const { admin, db } = getFirebase();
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
    const { db } = getFirebase();
    await db.collection(COLLECTION).doc(categoryId).delete();
    return {success: true};
  }
}

module.exports = CategoryService;

