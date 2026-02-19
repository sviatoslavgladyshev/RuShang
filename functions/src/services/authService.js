/**
 * Auth service (OTP + JWT)
 * - Stores OTPs and users in MySQL (via dbService)
 * - Sends SMS via Alibaba SMS (optional; falls back to logging)
 * - Issues JWT on successful verification
 */

const Db = require("./dbService");
const {v4: uuidv4} = require("uuid");
const jwt = require("jsonwebtoken");
const Core = require("@alicloud/pop-core");

const JWT_SECRET = process.env.JWT_SECRET || "dev-secret-change-me";
const OTP_TTL_SECONDS = 5 * 60;

function _smsClient() {
  const accessKeyId = process.env.ALIBABA_SMS_ACCESS_KEY_ID || process.env.ALIBABA_ACCESS_KEY_ID;
  const accessKeySecret = process.env.ALIBABA_SMS_ACCESS_KEY_SECRET || process.env.ALIBABA_ACCESS_KEY_SECRET;
  const endpoint = process.env.ALIBABA_SMS_ENDPOINT || "https://dysmsapi.aliyuncs.com";

  if (!accessKeyId || !accessKeySecret) return null;

  return new Core({
    accessKeyId,
    accessKeySecret,
    endpoint,
    apiVersion: "2017-05-25",
  });
}

async function _sendSmsViaAlibaba(phone, signName, templateCode, templateParams) {
  const client = _smsClient();
  if (!client) {
    console.warn("Alibaba SMS client not configured — skipping actual SMS send");
    console.log("SMS to", phone, "template", templateCode, "params", JSON.stringify(templateParams));
    return {success: true, info: "mock-sent"};
  }

  const regionId = process.env.ALIBABA_SMS_REGION || "cn-hangzhou";
  const params = {
    RegionId: regionId,
    PhoneNumbers: phone,
    SignName: signName,
    TemplateCode: templateCode,
    TemplateParam: JSON.stringify(templateParams),
  };

  try {
    const result = await client.request("SendSms", params, {method: "POST"});
    return result;
  } catch (err) {
    console.error("Alibaba SMS send error:", err);
    throw err;
  }
}

class AuthService {
  static async sendOtp(phone, {signName, templateCode} = {}) {
    const code = Math.floor(100000 + Math.random() * 900000).toString();
    const id = uuidv4();
    const expiresAt = new Date(Date.now() + OTP_TTL_SECONDS * 1000);

    try {
      await Db.query(`
        CREATE TABLE IF NOT EXISTS auth_otps (
          id VARCHAR(36) PRIMARY KEY,
          phone VARCHAR(64) NOT NULL,
          code VARCHAR(10) NOT NULL,
          expires_at DATETIME NOT NULL,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
      `);
    } catch (err) {
      console.warn("Could not create auth_otps table:", err.message);
    }

    try {
      await Db.query(
        "INSERT INTO auth_otps (id, phone, code, expires_at) VALUES (?, ?, ?, ?)",
        [id, phone, code, expiresAt],
      );
    } catch (err) {
      console.warn("Failed to persist OTP in DB:", err.message);
    }

    const smsSign = signName || process.env.ALIBABA_SMS_SIGN_NAME || "Orienta";
    const smsTemplate = templateCode || process.env.ALIBABA_SMS_TEMPLATE_CODE || null;

    if (smsTemplate) {
      try {
        await _sendSmsViaAlibaba(phone, smsSign, smsTemplate, {code});
      } catch (err) {
        console.warn("Failed to send SMS via Alibaba (continuing):", err.message);
      }
    } else {
      console.log("OTP for", phone, ":", code);
    }

    return {success: true, phone, ttl: OTP_TTL_SECONDS};
  }

  static async verifyOtp(phone, code) {
    try {
      await Db.query("DELETE FROM auth_otps WHERE expires_at < NOW()");
    } catch (err) { /* ignore */ }

    let rows = [];
    try {
      rows = await Db.query(
        "SELECT * FROM auth_otps WHERE phone = ? AND code = ? ORDER BY created_at DESC LIMIT 1",
        [phone, code],
      );
    } catch (err) {
      throw new Error("OTP verification failed (DB error)");
    }

    if (!rows || rows.length === 0) {
      throw new Error("invalid_code");
    }

    const otp = rows[0];
    const expiresAt = new Date(otp.expires_at);
    if (expiresAt < new Date()) {
      throw new Error("code_expired");
    }

    try {
      await Db.query("DELETE FROM auth_otps WHERE phone = ?", [phone]);
    } catch (err) { /* ignore */ }

    try {
      await Db.query(`
        CREATE TABLE IF NOT EXISTS users (
          id VARCHAR(36) PRIMARY KEY,
          phone VARCHAR(64) UNIQUE,
          email VARCHAR(255),
          first_name VARCHAR(255),
          last_name VARCHAR(255),
          profile_image_url TEXT,
          account_type VARCHAR(32) DEFAULT 'individual',
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
      `);
    } catch (err) {
      console.warn("Could not create users table:", err.message);
    }

    let userRows = [];
    try {
      userRows = await Db.query("SELECT * FROM users WHERE phone = ? LIMIT 1", [phone]);
    } catch (err) {
      console.warn("User lookup failed:", err.message);
    }

    let user;
    if (userRows && userRows.length > 0) {
      user = userRows[0];
    } else {
      const userId = uuidv4();
      try {
        await Db.query(
          "INSERT INTO users (id, phone, account_type) VALUES (?, ?, ?)",
          [userId, phone, "individual"],
        );
        const created = await Db.query("SELECT * FROM users WHERE id = ? LIMIT 1", [userId]);
        user = created[0];
      } catch (err) {
        console.warn("Failed to create user row:", err.message);
        user = {id: uuidv4(), phone, account_type: "individual"};
      }
    }

    const token = jwt.sign({sub: user.id, phone: user.phone}, JWT_SECRET, {expiresIn: "30d"});
    return {token, user};
  }

  static async getUserFromToken(token) {
    try {
      const decoded = jwt.verify(token, JWT_SECRET);
      const userId = decoded.sub;
      const rows = await Db.query("SELECT * FROM users WHERE id = ? LIMIT 1", [userId]);
      if (rows && rows.length > 0) return rows[0];
      return null;
    } catch (err) {
      return null;
    }
  }
}

module.exports = AuthService;
