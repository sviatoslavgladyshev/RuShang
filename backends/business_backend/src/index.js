const {onRequest} = require('firebase-functions/v2/https');
const {
  attachErrorHandler,
  createFirebaseHttpApp,
  requireAuth,
} = require('@rushang/shared-backend-core');
const {registerBusinessRoutes} = require('./routes/registerBusinessRoutes');

const app = createFirebaseHttpApp();

app.use('/business', requireAuth);
registerBusinessRoutes(app);
attachErrorHandler(app);

exports.businessApi = onRequest({region: 'asia-east2', invoker: 'public'}, app);
