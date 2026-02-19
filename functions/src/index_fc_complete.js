/**
 * Alibaba Cloud Function Compute Entry Point
 * Complete backend with all routes
 */

const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');

const app = express();

// Middleware
app.use(cors({ origin: true }));
app.use(bodyParser.urlencoded({ extended: true }));
app.use(bodyParser.json());
app.use(bodyParser.raw());

// Import routes
const authRoutes = require('./routes/authRoutes');
const businessRoutes = require('./routes/businessRoutes');
const categoryRoutes = require('./routes/categoryRoutes');
const chatRoutes = require('./routes/chatRoutes');
const serviceRequestRoutes = require('./routes/serviceRequestRoutes');
const notificationRoutes = require('./routes/notificationRoutes');
const userRoutes = require('./routes/userRoutes');
const businessOfferRoutes = require('./routes/businessOfferRoutes');
const b2bOfferRoutes = require('./routes/b2bOfferRoutes');
const recommendationRoutes = require('./routes/recommendationRoutes');
const ossRoutes = require('./routes/ossRoutes');
const dbRoutes = require('./routes/dbRoutes');

// API Routes - IMPORTANT: Put these BEFORE catch-all routes
app.use('/auth', authRoutes);
app.use('/businesses', businessRoutes);
app.use('/categories', categoryRoutes);
app.use('/chats', chatRoutes);
app.use('/service-requests', serviceRequestRoutes);
app.use('/notifications', notificationRoutes);
app.use('/users', userRoutes);
app.use('/business-offers', businessOfferRoutes);
app.use('/b2b-offers', b2bOfferRoutes);
app.use('/recommendations', recommendationRoutes);
app.use('/oss', ossRoutes);
app.use('/db', dbRoutes);

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Catch-all routes - Put these LAST (after all specific routes)
app.get('/*', (req, res) => {
  res.status(404).json({ error: 'Route not found', path: req.path });
});

app.post('/*', (req, res) => {
  res.status(404).json({ error: 'Route not found', path: req.path });
});

// IMPORTANT: In Custom Runtime, you MUST use app.listen()
// The port MUST match your Listening Port setting (9000)
app.listen(9000, () => {
  console.log('Server running on port 9000');
});
