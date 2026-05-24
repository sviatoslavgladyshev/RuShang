const {auth} = require("../firebase");

async function requireAuth(req, res, next) {
  if (process.env.RUSHANG_LOCAL_AUTH_DISABLED === 'true') {
    req.user = {
      uid: req.headers['x-local-user-id'] || process.env.RUSHANG_LOCAL_USER_ID || 'local_user',
      email: req.headers['x-local-user-email'] || 'local@example.com',
    };
    next();
    return;
  }

  const header = req.headers.authorization || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : null;

  if (!token) {
    res.status(401).json({success: false, error: "missing-auth-token"});
    return;
  }

  try {
    req.user = await auth.verifyIdToken(token);
    next();
  } catch (error) {
    res.status(401).json({success: false, error: "invalid-auth-token"});
  }
}

module.exports = {
  requireAuth,
};
