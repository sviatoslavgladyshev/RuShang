/**
 * Simple MySQL (RDS) service using mysql2/promise
 * Reads config from environment variables only
 */

const mysql = require("mysql2/promise");

const cfg = {
  host: process.env.ALIBABA_DB_HOST,
  user: process.env.ALIBABA_DB_USER,
  password: process.env.ALIBABA_DB_PASSWORD,
  database: process.env.ALIBABA_DB_DATABASE,
  port: process.env.ALIBABA_DB_PORT || 3306,
};

if (!cfg.host || !cfg.user || !cfg.password) {
  console.warn("DB config not fully provided (set ALIBABA_DB_HOST, ALIBABA_DB_USER, ALIBABA_DB_PASSWORD env vars)");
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
