const {admin, collections} = require('../firebase');

async function createNotification({recipientId, title, body, type, data = {}}) {
  if (!recipientId) return null;
  const ref = collections.notifications().doc();
  await ref.set({
    recipientId,
    title,
    body,
    type,
    data,
    read: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
  return ref.id;
}

module.exports = {
  createNotification,
};
