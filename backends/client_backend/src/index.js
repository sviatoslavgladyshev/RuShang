const {onRequest} = require('firebase-functions/v2/https');
const {
  attachErrorHandler,
  createFirebaseHttpApp,
  requireAuth,
} = require('@rushang/shared-backend-core');
const {registerClientRoutes} = require('./routes/registerClientRoutes');

const app = createFirebaseHttpApp();

app.use('/client', requireAuth);
registerClientRoutes(app);
attachErrorHandler(app);

exports.clientApi = onRequest({region: 'asia-east2', invoker: 'public'}, app);
