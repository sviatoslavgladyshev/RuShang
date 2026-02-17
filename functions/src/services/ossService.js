/**
 * Alibaba OSS service wrapper
 * - Reads config from `functions.config().alibaba` (recommended) or environment variables
 * - Exposes uploadBuffer(key, buffer, contentType)
 */

const OSS = require("ali-oss");
const functions = require("firebase-functions");

function _cfg() {
  // prefer environment vars, then attempt to read legacy functions.config() safely
  let firebaseCfg = {};
  try {
    firebaseCfg = typeof functions.config === "function" ? functions.config() : {};
  } catch (e) {
    firebaseCfg = {};
  }
  const cfg = (firebaseCfg && firebaseCfg.alibaba) || {};

  return {
    bucket: cfg.oss_bucket || process.env.ALIBABA_OSS_BUCKET,
    region: cfg.oss_region || process.env.ALIBABA_OSS_REGION,
    accessKeyId: cfg.oss_access_key_id || process.env.ALIBABA_OSS_ACCESS_KEY_ID,
    accessKeySecret: cfg.oss_access_key_secret || process.env.ALIBABA_OSS_ACCESS_KEY_SECRET,
    endpoint: cfg.oss_endpoint || process.env.ALIBABA_OSS_ENDPOINT,
  };
}

class OssService {
  static client() {
    if (this._client) return this._client;
    const cfg = _cfg();
    if (!cfg.bucket || (!cfg.accessKeyId && !cfg.accessKeySecret && !cfg.endpoint)) {
      throw new Error("OSS configuration missing. Set functions.config().alibaba or environment vars.");
    }

    this._client = new OSS({
      region: cfg.region,
      accessKeyId: cfg.accessKeyId,
      accessKeySecret: cfg.accessKeySecret,
      bucket: cfg.bucket,
      endpoint: cfg.endpoint || undefined,
      secure: true,
    });

    return this._client;
  }

  static async uploadBuffer(key, buffer, contentType = "application/octet-stream") {
    const client = this.client();
    const result = await client.put(key, buffer, {headers: {"Content-Type": contentType}});
    // result.url is usually available
    return result;
  }

  static async deleteObject(key) {
    const client = this.client();
    // delete returns {res: {statusCode: 204}} on success
    const result = await client.delete(key);
    return result;
  }

  static publicUrlForKey(key) {
    const cfg = _cfg();
    if (cfg.endpoint) {
      // custom endpoint
      return `https://${cfg.endpoint}/${key}`;
    }
    // default OSS host
    return `https://${cfg.bucket}.oss-${cfg.region}.aliyuncs.com/${key}`;
  }
}

module.exports = OssService;
