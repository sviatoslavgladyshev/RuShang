/**
 * OSS Controller
 * Endpoint(s):
 *  - POST /oss/upload  (protected)
 */

const OssService = require("../services/ossService");
const {v4: uuidv4} = require("uuid");

class OssController {
  static async upload(req, res) {
    try {
      if (!req.file || !req.file.buffer) {
        return res.status(400).json({error: "No file uploaded"});
      }

      const originalName = req.file.originalname || "file";
      const ext = originalName.includes(".") ? originalName.slice(originalName.lastIndexOf(".")) : "";
      // allow client to pass a folder path (e.g. `profile_images`) or default to `uploads`
      const uploadPath = (req.body && req.body.path) || "uploads";
      const key = `${uploadPath}/${Date.now()}_${uuidv4()}${ext}`;

      const result = await OssService.uploadBuffer(key, req.file.buffer, req.file.mimetype);
      const url = result && result.url ? result.url : OssService.publicUrlForKey(key);

      return res.json({key, url});
    } catch (err) {
      console.error("OSS upload error:", err);
      return res.status(500).json({error: err.message});
    }
  }

  static async delete(req, res) {
    try {
      // Accept either JSON body { key } or { url } or query string ?key=... ?url=...
      const key = req.body?.key || req.query?.key || (req.body?.url || req.query?.url || null);
      let objectKey = null;

      if (!key) {
        return res.status(400).json({error: "Missing `key` or `url` to delete"});
      }

      // If a full URL was provided, extract the path after bucket host
      if ((key || "").startsWith("http")) {
        const urlObj = new URL(key);
        objectKey = urlObj.pathname.replace(/^\//, "");
      } else {
        objectKey = key;
      }

      await OssService.deleteObject(objectKey);
      return res.json({success: true});
    } catch (err) {
      console.error("OSS delete error:", err);
      return res.status(500).json({error: err.message});
    }
  }
}

module.exports = OssController;
