const {collections} = require('../firebase');
const {createError} = require('../utils/httpError');

async function loadUserProfile(req, res, next) {
  try {
    const snapshot = await collections.users().doc(req.user.uid).get();
    req.userProfile = snapshot.exists ? {id: snapshot.id, ...snapshot.data()} : null;
    next();
  } catch (error) {
    next(error);
  }
}

function getAccountType(profile) {
  return profile?.accountType || 'individual';
}

function isAdmin(profile) {
  if (!profile) return false;
  if (profile.accountType === 'admin' || profile.role === 'admin') return true;
  if (Array.isArray(profile.roles) && profile.roles.includes('admin')) return true;
  return false;
}

function requireAccountType(...allowedTypes) {
  return (req, res, next) => {
    const accountType = getAccountType(req.userProfile);
    if (isAdmin(req.userProfile) || allowedTypes.includes(accountType)) {
      next();
      return;
    }
    next(createError(403, 'forbidden-account-type', 'This account cannot access the requested resource', {
      allowedTypes,
      accountType,
    }));
  };
}

module.exports = {
  loadUserProfile,
  getAccountType,
  isAdmin,
  requireAccountType,
};
