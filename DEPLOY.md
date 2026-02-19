# Deploy to Alibaba Cloud Function Compute

## Quick Start

```bash
./create-function-zip.sh
./deploy-via-cli.sh
```

## Configure

Edit `deploy-via-cli.sh`:
- `SERVICE_NAME="rushang-service"`
- `OSS_BUCKET="rushang-function-code"`

## After Deploy

1. **Startup Command:** `node index_fc.js`
2. **Listening Port:** `9000`
3. **Environment Variables:** Set DB credentials, JWT secret, Alibaba SMS config

### Required Environment Variables

- `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` - MySQL RDS credentials
- `JWT_SECRET` - Secret for JWT token signing
- `ALIBABA_SMS_ACCESS_KEY_ID`, `ALIBABA_SMS_ACCESS_KEY_SECRET` - For SMS OTP (optional)
- `ALIBABA_SMS_SIGN_NAME`, `ALIBABA_SMS_TEMPLATE_CODE` - SMS template config
- `ALIBABA_ACCESS_KEY_ID`, `ALIBABA_ACCESS_KEY_SECRET` - For OSS
- `ALIBABA_OSS_ENDPOINT`, `ALIBABA_OSS_BUCKET` - OSS config

## Test

```bash
curl https://api-npfxjdjidh.cn-hangzhou.fcapp.run/health
```

## Authentication

Uses **JWT-based authentication** with phone OTP:
- `POST /auth/send-otp` - Send OTP to phone
- `POST /auth/verify-otp` - Verify OTP and get JWT token
- `GET /auth/me` - Get current user (requires Bearer token)

No Firebase or IDaaS required - pure Alibaba Cloud services.
