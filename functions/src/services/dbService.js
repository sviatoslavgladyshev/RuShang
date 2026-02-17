/**
 * Simple MySQL (RDS / PolarDB) service using mysql2/promise
 * Reads config from `functions.config().alibaba_db` or `functions.config().alibaba.db` or env vars
 */

const mysql = require("mysql2/promise");
const functions = require("firebase-functions");

function _cfg() {
  // Prefer environment variables; attempt to read legacy functions.config() safely
  let firebaseCfg = {};
  try {
    firebaseCfg = typeof functions.config === "function" ? functions.config() : {};
  } catch (e) {
    firebaseCfg = {};
  }
  const top = (firebaseCfg && (firebaseCfg.alibaba_db || (firebaseCfg.alibaba && firebaseCfg.alibaba.db))) || {};

  return {
    host: top.host || process.env.ALIBABA_DB_HOST,
    user: top.user || process.env.ALIBABA_DB_USER,
    password: top.password || process.env.ALIBABA_DB_PASSWORD,
    database: top.database || process.env.ALIBABA_DB_DATABASE,
    port: top.port || process.env.ALIBABA_DB_PORT || 3306,
  };
}

const cfg = _cfg();
if (!cfg.host || !cfg.user || !cfg.password) {
  // don't throw at import time; operations will fail with clear message
  console.warn("DB config not fully provided for Alibaba RDS (set functions.config().alibaba_db or env vars)");
}

const pool = mysql.createPool({
  host: cfg.host,
  user: cfg.user,
  password: cfg.password,
  database: cfg.database,
  port: cfg.port,
  waitForConnections: true,
  connectionLimit: 10,
});

async function query(sql, params = []) {
  const [rows] = await pool.query(sql, params);
  return rows;
}

module.exports = {pool, query};
