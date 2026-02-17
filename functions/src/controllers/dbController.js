/**
 * DB Controller
 * - GET /db/status  => simple connectivity check
 */

const Db = require("../services/dbService");

class DbController {
  static async status(req, res) {
    try {
      const rows = await Db.query("SELECT 1 as ok");
      return res.json({ok: true, result: rows[0]});
    } catch (err) {
      console.error("DB status error:", err);
      return res.status(500).json({ok: false, error: err.message});
    }
  }
}

module.exports = DbController;
