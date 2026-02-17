const express = require("express");
const router = express.Router();
const OssController = require("../controllers/ossController");
const {requireAuth} = require("../middleware/auth");
const multer = require("multer");

// store files in memory then stream to OSS
const upload = multer({storage: multer.memoryStorage(), limits: {fileSize: 20 * 1024 * 1024}});

// Upload a single file (field name: `file`)
router.post("/upload", requireAuth, upload.single("file"), OssController.upload);

// Delete by `key` or full `url` (body or query)
router.delete("/", requireAuth, OssController.delete);

module.exports = router;
