const cors = require("cors");
const express = require("express");

function createFirebaseHttpApp() {
  const app = express();
  app.use(cors({origin: true}));
  app.use(express.json());
  app.get("/health", (req, res) => {
    res.json({status: "ok", timestamp: new Date().toISOString()});
  });
  return app;
}

module.exports = {
  createFirebaseHttpApp,
};
