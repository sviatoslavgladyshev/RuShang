const {auth} = require("../firebase");

async function requireAuth(req, res, next) {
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
