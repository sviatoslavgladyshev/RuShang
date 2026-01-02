/**
 * Category Routes
 */

const express = require("express");
const router = express.Router();
const CategoryController = require("../controllers/categoryController");

// All category routes are public
router.get("/", CategoryController.getAll);
router.get("/:id", CategoryController.getById);
router.get("/:id/subcategories", CategoryController.getSubcategories);

module.exports = router;

