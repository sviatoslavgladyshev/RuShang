const express = require("express");
const router = express.Router();
const DbController = require("../controllers/dbController");
const {requireAuth} = require("../middleware/auth");

// Protected status check
router.get("/status", requireAuth, DbController.status);

module.exports = router;
