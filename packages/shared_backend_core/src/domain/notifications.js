const {admin, collections} = require('../firebase');

const FCM_CHANNEL_ID = 'expandly_foreground_notifications';

function stringifyData(data = {}) {
  return Object.fromEntries(
    Object.entries(data)
      .filter(([, value]) => value !== undefined && value !== null)
      .map(([key, value]) => [key, String(value)])
  );
}

async function getRecipientTokens(recipientId) {
  const userDoc = await collections.users().doc(recipientId).get();
  const user = userDoc.data() || {};
  return Array.from(new Set([
    user.fcmToken,
    ...(Array.isArray(user.notificationTokens) ? user.notificationTokens : []),
  ].filter((token) => typeof token === 'string' && token.trim().length > 0)));
}

async function sendFcmNotification({recipientId, title, body, type, data = {}}) {
  if (!recipientId || !title || !body) return {sent: false, count: 0};

  const tokens = await getRecipientTokens(recipientId);
  if (tokens.length === 0) return {sent: false, count: 0};

  const payload = {
    notification: {title, body},
    data: stringifyData({type, ...data}),
    android: {
      notification: {
        channelId: FCM_CHANNEL_ID,
      },
    },
    apns: {
      payload: {
        aps: {
          sound: 'default',
        },
      },
    },
  };

  const results = await Promise.allSettled(
    tokens.map((token) => admin.messaging().send({...payload, token}))
  );
  return {
    sent: results.some((result) => result.status === 'fulfilled'),
    count: results.filter((result) => result.status === 'fulfilled').length,
  };
}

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

  try {
    const fcmResult = await sendFcmNotification({
      recipientId,
      title,
      body,
      type,
      data,
    });
    await ref.set({
      fcmSent: fcmResult.sent,
      fcmSentCount: fcmResult.count,
      fcmSentAt: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});
  } catch (error) {
    await ref.set({
      fcmSent: false,
      fcmError: error?.code || error?.message || 'fcm-send-failed',
      fcmSentAt: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});
  }

  return ref.id;
}

function createBookingRequestReceivedNotification({businessOwnerId, bookingId, businessId, title, body}) {
  return createNotification({
    recipientId: businessOwnerId,
    title,
    body,
    type: 'bookingRequestReceived',
    data: {bookingId, businessId},
  });
}

function createBookingStatusNotification({userId, bookingId, businessId, status, title, body}) {
  return createNotification({
    recipientId: userId,
    title,
    body,
    type: status === 'rejected' ? 'bookingRejected' : 'bookingConfirmed',
    data: {bookingId, businessId, status},
  });
}

function createChatMessageNotification({recipientId, chatId, messageId, senderId, title, body}) {
  return createNotification({
    recipientId,
    title,
    body,
    type: 'chatMessageReceived',
    data: {chatId, messageId, senderId},
  });
}

module.exports = {
  createNotification,
  createBookingRequestReceivedNotification,
  createBookingStatusNotification,
  createChatMessageNotification,
  sendFcmNotification,
};
