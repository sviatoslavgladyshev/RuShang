/**
 * Alibaba Cloud Function Compute Entry Point
 * Simple Express app adapter
 */

const express = require('express');
const bodyParser = require('body-parser');

const app = express();

app.use(bodyParser.urlencoded({ extended: true }));
app.use(bodyParser.json());
app.use(bodyParser.raw());

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Catch-all routes
app.get('/*', (req, res) => {
  res.send('Hello World!');
});

app.post('/*', (req, res) => {
  res.send('Hello World!');
});

// Alibaba Cloud Function Compute handler
// DO NOT use app.listen() - Function Compute handles the server
exports.handler = (req, res) => {
  // Function Compute passes req/res directly to Express
  app(req, res);
};
