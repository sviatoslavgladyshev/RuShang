const admin = require('firebase-admin');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const functions = require('firebase-functions');

// Read JWT secret safely (fallback to env)
let _firebaseCfg = {};
try {
  _firebaseCfg = typeof functions.config === 'function' ? functions.config() : {};
} catch (e) {
  _firebaseCfg = {};
}
const JWT_SECRET = (_firebaseCfg.auth && _firebaseCfg.auth.jwt_secret) || process.env.JWT_SECRET || 'dev-secret-change-me';

async function registerEmail(req, res) {
  try {
    const {email, password, firstName, lastName, phone} = req.body || {};
    if (!email || !password) return res.status(400).json({success: false, error: 'Missing email or password'});

    const emailLower = email.toLowerCase();

    // Check if an account already exists (email_accounts collection)
    const acctSnap = await admin.firestore().collection('email_accounts').doc(emailLower).get();
    if (acctSnap.exists) {
      return res.status(400).json({success: false, error: 'email_already_exists'});
    }

    // Hash password
    const salt = bcrypt.genSaltSync(10);
    const hash = bcrypt.hashSync(password, salt);

    // Create user document in `users` collection
    const userRef = admin.firestore().collection('users').doc();
    const userId = userRef.id;
    const userData = {
      email: emailLower,
      firstName: firstName || null,
      lastName: lastName || null,
      phone: phone || null,
      accountType: 'individual',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    await userRef.set(userData);

    // Persist email account (document ID = emailLower)
    await admin.firestore().collection('email_accounts').doc(emailLower).set({
      userId,
      email: emailLower,
      passwordHash: hash,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Issue JWT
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

    const emailLower = email.toLowerCase();
    const acctRef = admin.firestore().collection('email_accounts').doc(emailLower);
    const acctSnap = await acctRef.get();
    if (!acctSnap.exists) return res.status(400).json({success: false, error: 'invalid_credentials'});

    const acct = acctSnap.data();
    const hash = acct.passwordHash;
    if (!bcrypt.compareSync(password, hash)) {
      return res.status(400).json({success: false, error: 'invalid_credentials'});
    }

    // Load user profile
    const userId = acct.userId;
    const userSnap = await admin.firestore().collection('users').doc(userId).get();
    const user = userSnap.exists ? {id: userSnap.id, ...userSnap.data()} : {id: userId, email: emailLower};

    // Issue JWT
    const token = jwt.sign({sub: userId, email: emailLower}, JWT_SECRET, {expiresIn: '30d'});

    return res.json({success: true, data: {token, user}});
  } catch (err) {
    console.error('loginEmail error:', err);
    return res.status(500).json({success: false, error: err.message});
  }
}

module.exports = {registerEmail, loginEmail};