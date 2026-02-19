/**
 * Alibaba Cloud Function Compute Entry Point
 * Root-level index.js that works with src/ folder structure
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

// Import routes from src folder
const ossRoutes = require('./src/routes/ossRoutes');
const dbRoutes = require('./src/routes/dbRoutes');
const authRoutes = require('./src/routes/authRoutes');

// API Routes
app.use('/oss', ossRoutes);
app.use('/db', dbRoutes);
app.use('/auth', authRoutes);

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
