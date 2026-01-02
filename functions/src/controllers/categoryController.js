/**
 * Category Controller
 * Handles HTTP requests for categories
 */

const CategoryService = require("../services/categoryService");

class CategoryController {
  /**
   * GET /api/categories
   */
  static async getAll(req, res) {
    try {
      const {withImages} = req.query;

      let categories;
      if (withImages === "true") {
        categories = await CategoryService.getWithImages();
      } else {
        categories = await CategoryService.getAll();
      }

      res.json({success: true, data: categories});
    } catch (error) {
      console.error("Error getting categories:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/categories/:id
   */
  static async getById(req, res) {
    try {
      const {id} = req.params;
      const category = await CategoryService.getById(id);

      if (!category) {
        return res.status(404).json({success: false, error: "Category not found"});
      }

      res.json({success: true, data: category});
    } catch (error) {
      console.error("Error getting category:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/categories/:id/subcategories
   */
  static async getSubcategories(req, res) {
    try {
      const {id} = req.params;
      const subcategories = await CategoryService.getSubcategories(id);
      res.json({success: true, data: subcategories});
    } catch (error) {
      console.error("Error getting subcategories:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }
}

module.exports = CategoryController;

