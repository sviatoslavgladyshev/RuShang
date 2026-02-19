const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const Db = require('../services/dbService');
const {v4: uuidv4} = require('uuid');

const JWT_SECRET = process.env.JWT_SECRET || 'dev-secret-change-me';

function _getTransporter() {
  const nodemailer = require('nodemailer');
  const smtpHost = process.env.SMTP_HOST;
  const smtpUser = process.env.SMTP_USER;
  const smtpPass = process.env.SMTP_PASS;
  if (!smtpHost || !smtpUser || !smtpPass) return null;
  return nodemailer.createTransport({
    host: smtpHost,
    port: parseInt(process.env.SMTP_PORT || '465', 10),
    secure: true,
    auth: {user: smtpUser, pass: smtpPass},
  });
}

function _buildCodeEmail({code, title, heading, message}) {
  return `<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head>
<body style="margin:0;padding:0;background:#f4f4f7;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif">
  <table width="100%" cellpadding="0" cellspacing="0" style="background:#f4f4f7;padding:40px 0">
    <tr><td align="center">
      <table width="420" cellpadding="0" cellspacing="0" style="background:#ffffff;border-radius:12px;overflow:hidden;box-shadow:0 2px 8px rgba(0,0,0,0.06)">
        <tr>
          <td style="background:linear-gradient(135deg,#6366f1,#8b5cf6);padding:32px 40px;text-align:center">
            <h1 style="margin:0;color:#ffffff;font-size:22px;font-weight:700;letter-spacing:-0.3px">${heading}</h1>
          </td>
        </tr>
        <tr>
          <td style="padding:36px 40px 20px">
            <p style="margin:0 0 24px;color:#374151;font-size:15px;line-height:1.6">${message}</p>
            <div style="background:#f8f5ff;border:2px dashed #8b5cf6;border-radius:10px;padding:20px;text-align:center;margin:0 0 24px">
              <span style="font-size:36px;font-weight:800;letter-spacing:8px;color:#6366f1;font-family:'Courier New',monospace">${code}</span>
            </div>
            <p style="margin:0 0 8px;color:#9ca3af;font-size:13px;text-align:center">This code expires in <strong>15 minutes</strong></p>
            <p style="margin:0;color:#9ca3af;font-size:13px;text-align:center">If you didn't request this, you can safely ignore this email.</p>
          </td>
        </tr>
        <tr>
          <td style="padding:20px 40px 28px;text-align:center;border-top:1px solid #f3f4f6">
            <p style="margin:0;color:#d1d5db;font-size:12px">RuShang &mdash; Your community, simplified</p>
          </td>
        </tr>
      </table>
    </td></tr>
  </table>
</body>
</html>`;
}

async function _ensureTables() {
  await Db.query(`
    CREATE TABLE IF NOT EXISTS email_accounts (
      email VARCHAR(255) PRIMARY KEY,
      user_id VARCHAR(36) NOT NULL,
      password_hash VARCHAR(255) NOT NULL,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
  `);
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
}

async function _ensureEmailCodesTable() {
  await Db.query(`
    CREATE TABLE IF NOT EXISTS email_codes (
      email VARCHAR(255) PRIMARY KEY,
      code VARCHAR(10) NOT NULL,
      expires_at DATETIME NOT NULL,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
  `);
}

async function sendEmailCode(req, res) {
  try {
    const {email} = req.body || {};
    if (!email) return res.status(400).json({success: false, error: 'Missing email'});

    await _ensureEmailCodesTable();
    const emailLower = email.toLowerCase();
    const code = Math.floor(100000 + Math.random() * 900000).toString();
    const expiresAt = new Date(Date.now() + 15 * 60 * 1000);

    await Db.query(
      'REPLACE INTO email_codes (email, code, expires_at) VALUES (?, ?, ?)',
      [emailLower, code, expiresAt],
    );

    console.log(`Email verification code for ${emailLower}: ${code}`);

    try {
      const transporter = _getTransporter();
      if (transporter) {
        const html = _buildCodeEmail({
          code,
          title: 'Verification Code',
          heading: 'Verify Your Email',
          message: 'Use the code below to verify your email address and complete your registration.',
        });
        await transporter.sendMail({
          from: `"RuShang" <${process.env.SMTP_USER}>`,
          to: emailLower,
          subject: 'Your Verification Code',
          text: `Your verification code is: ${code}\n\nThis code expires in 15 minutes.`,
          html,
        });
      }
    } catch (mailErr) {
      console.warn('Email send failed (continuing):', mailErr.message);
    }

    return res.json({success: true, message: 'Verification code sent'});
  } catch (err) {
    console.error('sendEmailCode error:', err);
    return res.status(500).json({success: false, error: err.message});
  }
}

async function verifyEmailCode(req, res) {
  try {
    const {email, code} = req.body || {};
    if (!email || !code) return res.status(400).json({success: false, error: 'Missing email or code'});

    await _ensureEmailCodesTable();
    const emailLower = email.toLowerCase();

    const rows = await Db.query(
      'SELECT * FROM email_codes WHERE email = ? AND code = ? LIMIT 1',
      [emailLower, code],
    );

    if (!rows || rows.length === 0) {
      return res.status(400).json({success: false, error: 'invalid_code'});
    }

    if (new Date(rows[0].expires_at) < new Date()) {
      return res.status(400).json({success: false, error: 'code_expired'});
    }

    await Db.query('DELETE FROM email_codes WHERE email = ?', [emailLower]);

    return res.json({success: true, message: 'Email verified'});
  } catch (err) {
    console.error('verifyEmailCode error:', err);
    return res.status(500).json({success: false, error: err.message});
  }
}

async function registerEmail(req, res) {
  try {
    const {email, password, firstName, lastName, phone} = req.body || {};
    if (!email || !password) return res.status(400).json({success: false, error: 'Missing email or password'});

    await _ensureTables();
    const emailLower = email.toLowerCase();

    const existing = await Db.query('SELECT email FROM email_accounts WHERE email = ? LIMIT 1', [emailLower]);
    if (existing && existing.length > 0) {
      return res.status(400).json({success: false, error: 'email_already_exists'});
    }

    const salt = bcrypt.genSaltSync(10);
    const hash = bcrypt.hashSync(password, salt);

    const userId = uuidv4();
    await Db.query(
      'INSERT INTO users (id, email, first_name, last_name, phone, account_type) VALUES (?, ?, ?, ?, ?, ?)',
      [userId, emailLower, firstName || null, lastName || null, phone || null, 'individual'],
    );

    await Db.query(
      'INSERT INTO email_accounts (email, user_id, password_hash) VALUES (?, ?, ?)',
      [emailLower, userId, hash],
    );

    const token = jwt.sign({sub: userId, email: emailLower}, JWT_SECRET, {expiresIn: '30d'});
    return res.json({success: true, data: {token, user: {id: userId, email: emailLower, firstName, lastName}}});
  } catch (err) {
    console.error('registerEmail error:', err);
    return res.status(500).json({success: false, error: err.message});
  }
}

async function loginEmail(req, res) {
  try {
    const {email, password} = req.body || {};
    if (!email || !password) return res.status(400).json({success: false, error: 'Missing email or password'});

    await _ensureTables();
    const emailLower = email.toLowerCase();

    const rows = await Db.query('SELECT * FROM email_accounts WHERE email = ? LIMIT 1', [emailLower]);
    if (!rows || rows.length === 0) return res.status(400).json({success: false, error: 'invalid_credentials'});

    const acct = rows[0];
    if (!bcrypt.compareSync(password, acct.password_hash)) {
      return res.status(400).json({success: false, error: 'invalid_credentials'});
    }

    const userId = acct.user_id;
    const userRows = await Db.query('SELECT * FROM users WHERE id = ? LIMIT 1', [userId]);
    const user = userRows && userRows.length > 0 ? userRows[0] : {id: userId, email: emailLower};

    const token = jwt.sign({sub: userId, email: emailLower}, JWT_SECRET, {expiresIn: '30d'});
    return res.json({success: true, data: {token, user}});
  } catch (err) {
    console.error('loginEmail error:', err);
    return res.status(500).json({success: false, error: err.message});
  }
}

async function forgotPassword(req, res) {
  try {
    const {email} = req.body || {};
    if (!email) return res.status(400).json({success: false, error: 'Missing email'});

    await _ensureTables();
    const emailLower = email.toLowerCase();

    const rows = await Db.query('SELECT * FROM email_accounts WHERE email = ? LIMIT 1', [emailLower]);
    if (!rows || rows.length === 0) {
      return res.json({success: true, message: 'If the email exists, a reset code has been sent'});
    }

    const code = Math.floor(100000 + Math.random() * 900000).toString();
    const expiresAt = new Date(Date.now() + 15 * 60 * 1000);

    await Db.query(`
      CREATE TABLE IF NOT EXISTS password_resets (
        email VARCHAR(255) PRIMARY KEY,
        code VARCHAR(10) NOT NULL,
        expires_at DATETIME NOT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    `);

    await Db.query(
      'REPLACE INTO password_resets (email, code, expires_at) VALUES (?, ?, ?)',
      [emailLower, code, expiresAt],
    );

    // TODO: Send email via Alibaba DirectMail or Nodemailer
    // For now, log it (in production, send actual email)
    console.log(`Password reset code for ${emailLower}: ${code}`);

    try {
      const nodemailer = require('nodemailer');
      const smtpHost = process.env.SMTP_HOST;
      const smtpUser = process.env.SMTP_USER;
      const smtpPass = process.env.SMTP_PASS;
      if (smtpHost && smtpUser && smtpPass) {
        const transporter = nodemailer.createTransport({
          host: smtpHost,
          port: parseInt(process.env.SMTP_PORT || '465', 10),
          secure: true,
          auth: {user: smtpUser, pass: smtpPass},
        });
        const html = _buildCodeEmail({
          code,
          title: 'Password Reset',
          heading: 'Reset Your Password',
          message: 'We received a request to reset your password. Use the code below to set a new one.',
        });
        await transporter.sendMail({
          from: `"RuShang" <${smtpUser}>`,
          to: emailLower,
          subject: 'Password Reset Code',
          text: `Your password reset code is: ${code}\n\nThis code expires in 15 minutes.`,
          html,
        });
      }
    } catch (mailErr) {
      console.warn('Email send failed (continuing):', mailErr.message);
    }

    return res.json({success: true, message: 'If the email exists, a reset code has been sent'});
  } catch (err) {
    console.error('forgotPassword error:', err);
    return res.status(500).json({success: false, error: err.message});
  }
}

async function resetPassword(req, res) {
  try {
    const {email, code, newPassword} = req.body || {};
    if (!email || !code || !newPassword) {
      return res.status(400).json({success: false, error: 'Missing email, code, or newPassword'});
    }

    const emailLower = email.toLowerCase();

    const rows = await Db.query(
      'SELECT * FROM password_resets WHERE email = ? AND code = ? LIMIT 1',
      [emailLower, code],
    );

    if (!rows || rows.length === 0) {
      return res.status(400).json({success: false, error: 'invalid_code'});
    }

    if (new Date(rows[0].expires_at) < new Date()) {
      return res.status(400).json({success: false, error: 'code_expired'});
    }

    const salt = bcrypt.genSaltSync(10);
    const hash = bcrypt.hashSync(newPassword, salt);

    await Db.query('UPDATE email_accounts SET password_hash = ? WHERE email = ?', [hash, emailLower]);
    await Db.query('DELETE FROM password_resets WHERE email = ?', [emailLower]);

    return res.json({success: true, message: 'Password has been reset'});
  } catch (err) {
    console.error('resetPassword error:', err);
    return res.status(500).json({success: false, error: err.message});
  }
}

async function changePassword(req, res) {
  try {
    const authHeader = req.headers.authorization || '';
    const token = authHeader.replace(/^Bearer\s+/i, '') || null;
    if (!token) return res.status(401).json({success: false, error: 'Missing token'});

    let decoded;
    try {
      decoded = jwt.verify(token, JWT_SECRET);
    } catch (e) {
      return res.status(401).json({success: false, error: 'Invalid token'});
    }

    const {currentPassword, newPassword} = req.body || {};
    if (!currentPassword || !newPassword) {
      return res.status(400).json({success: false, error: 'Missing currentPassword or newPassword'});
    }

    const emailLower = decoded.email;
    if (!emailLower) return res.status(400).json({success: false, error: 'Token does not contain email'});

    const rows = await Db.query('SELECT * FROM email_accounts WHERE email = ? LIMIT 1', [emailLower]);
    if (!rows || rows.length === 0) {
      return res.status(400).json({success: false, error: 'Account not found'});
    }

    if (!bcrypt.compareSync(currentPassword, rows[0].password_hash)) {
      return res.status(400).json({success: false, error: 'invalid_credentials'});
    }

    const salt = bcrypt.genSaltSync(10);
    const hash = bcrypt.hashSync(newPassword, salt);
    await Db.query('UPDATE email_accounts SET password_hash = ? WHERE email = ?', [hash, emailLower]);

    return res.json({success: true, message: 'Password changed'});
  } catch (err) {
    console.error('changePassword error:', err);
    return res.status(500).json({success: false, error: err.message});
  }
}

async function deleteAccount(req, res) {
  try {
    const authHeader = req.headers.authorization || '';
    const token = authHeader.replace(/^Bearer\s+/i, '') || null;
    if (!token) return res.status(401).json({success: false, error: 'Missing token'});

    let decoded;
    try {
      decoded = jwt.verify(token, JWT_SECRET);
    } catch (e) {
      return res.status(401).json({success: false, error: 'Invalid token'});
    }

    const userId = decoded.sub;
    const email = decoded.email;

    if (email) {
      await Db.query('DELETE FROM email_accounts WHERE email = ?', [email]).catch(() => {});
      await Db.query('DELETE FROM password_resets WHERE email = ?', [email]).catch(() => {});
    }
    await Db.query('DELETE FROM users WHERE id = ?', [userId]).catch(() => {});
    await Db.query('DELETE FROM auth_otps WHERE phone IN (SELECT phone FROM users WHERE id = ?)', [userId]).catch(() => {});

    return res.json({success: true, message: 'Account deleted'});
  } catch (err) {
    console.error('deleteAccount error:', err);
    return res.status(500).json({success: false, error: err.message});
  }
}

module.exports = {sendEmailCode, verifyEmailCode, registerEmail, loginEmail, forgotPassword, resetPassword, changePassword, deleteAccount};
