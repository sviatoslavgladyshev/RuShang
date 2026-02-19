/**
 * Alibaba OSS service wrapper
 * Reads config from environment variables
 */

const OSS = require("ali-oss");

function _cfg() {
  return {
    bucket: process.env.ALIBABA_OSS_BUCKET,
    region: process.env.ALIBABA_OSS_REGION,
    accessKeyId: process.env.ALIBABA_OSS_ACCESS_KEY_ID || process.env.ALIBABA_ACCESS_KEY_ID,
    accessKeySecret: process.env.ALIBABA_OSS_ACCESS_KEY_SECRET || process.env.ALIBABA_ACCESS_KEY_SECRET,
    endpoint: process.env.ALIBABA_OSS_ENDPOINT,
  };
}

class OssService {
  static client() {
    if (this._client) return this._client;
    const cfg = _cfg();
    if (!cfg.bucket || (!cfg.accessKeyId && !cfg.accessKeySecret && !cfg.endpoint)) {
      throw new Error("OSS configuration missing. Set ALIBABA_OSS_* environment variables.");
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
    return result;
  }

  static async deleteObject(key) {
    const client = this.client();
    const result = await client.delete(key);
    return result;
  }

  static publicUrlForKey(key) {
    const cfg = _cfg();
    if (cfg.endpoint) {
      return `https://${cfg.endpoint}/${key}`;
    }
    return `https://${cfg.bucket}.oss-${cfg.region}.aliyuncs.com/${key}`;
  }
}

module.exports = OssService;
