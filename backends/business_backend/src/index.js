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

if (require.main === module) {
  const port = Number.parseInt(process.env.PORT || '5002', 10);
  app.listen(port, () => {
    console.log(`Business backend listening on http://localhost:${port}`);
  });
}

exports.businessApi = onRequest({region: 'asia-east2', invoker: 'public'}, app);
