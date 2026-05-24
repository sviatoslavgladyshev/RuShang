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

if (require.main === module) {
  const port = Number.parseInt(process.env.PORT || '5001', 10);
  app.listen(port, () => {
    console.log(`Client backend listening on http://localhost:${port}`);
  });
}

exports.clientApi = onRequest({region: 'asia-east2', invoker: 'public'}, app);
