# Alibaba Cloud Setup Guide

This guide will help you set up Alibaba Cloud alongside Firebase for your Flutter app.

## Overview

The app now supports dual backend providers:
- **Firebase**: For international users (Russia, Europe, Americas, etc.)
- **Alibaba Cloud**: For Chinese users (China, Hong Kong, Macau, Taiwan)

The app automatically detects the user's region and uses the appropriate backend.

## Step 1: Create Alibaba Cloud Account

1. Go to [Alibaba Cloud](https://www.alibabacloud.com/)
2. Sign up for an account
3. Complete identity verification (required for China services)

## Step 2: Create OSS Bucket

1. Log in to [Alibaba Cloud Console](https://ecs.console.aliyun.com/)
2. Navigate to **Object Storage Service (OSS)**
3. Click **Create Bucket**
4. Configure:
   - **Bucket Name**: `orienta-app` (or your preferred name)
   - **Region**: Choose `China (Shanghai)` or your preferred region
   - **Storage Class**: Standard
   - **Access Control**: Public Read (for public image access)
5. Click **OK**

## Step 3: Get Access Keys

1. In Alibaba Cloud Console, go to **AccessKey Management**
2. Click **Create AccessKey**
3. **Important**: Save the AccessKey ID and AccessKey Secret immediately
4. You won't be able to see the secret again!

## Step 4: Configure Environment Variables

Add the following to your `.env` file:

```env
# Alibaba Cloud OSS Configuration
ALIBABA_ACCESS_KEY_ID=your_access_key_id_here
ALIBABA_ACCESS_KEY_SECRET=your_access_key_secret_here
ALIBABA_OSS_ENDPOINT=oss-cn-shanghai.aliyuncs.com
ALIBABA_OSS_BUCKET=orienta-app
```

**Security Note**: Never commit `.env` file to version control!

## Step 5: Set OSS Bucket Permissions

1. Go to your OSS bucket in the console
2. Click **Access Control** → **Bucket Policy**
3. Add a policy to allow public read access:

```json
{
  "Version": "1",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": "*",
      "Action": "oss:GetObject",
      "Resource": "acs:oss:*:*:orienta-app/*"
    }
  ]
}
```

## Step 6: Configure CORS (if needed)

If you need to access OSS from web browsers:

1. Go to **Bucket Settings** → **Cross-Origin Resource Sharing (CORS)**
2. Add CORS rule:
   - **Allowed Origins**: `*` (or your domain)
   - **Allowed Methods**: `GET`, `PUT`, `POST`, `DELETE`
   - **Allowed Headers**: `*`
   - **Expose Headers**: `ETag`, `x-oss-request-id`
   - **Max Age**: `3600`

## Step 7: Test the Setup

Run the app and test image uploads. The app will:
- Automatically detect if user is in China
- Use Alibaba Cloud OSS for Chinese users
- Use Firebase Storage for international users

## Region Detection

The app automatically detects user region based on:
1. Device locale settings
2. Saved user preference
3. Falls back to Firebase (international) if detection fails

### Manual Region Override

Users can manually set their region in app settings (if you implement this feature).

## Supported Regions

### Alibaba Cloud (China):
- CN (China)
- HK (Hong Kong)
- MO (Macau)
- TW (Taiwan)

### Firebase (International):
- All other regions default to Firebase
- Includes: RU, US, GB, DE, FR, IT, ES, CA, AU, JP, KR, etc.

## Troubleshooting

### Upload Fails
- Check that AccessKey ID and Secret are correct
- Verify bucket name matches configuration
- Ensure bucket is in the correct region
- Check network connectivity (China users need good internet)

### Images Not Loading
- Verify bucket has public read access
- Check CORS settings if accessing from web
- Verify endpoint URL is correct

### Authentication Errors
- Ensure AccessKey has OSS permissions
- Check IAM policies in Alibaba Cloud Console

## Cost Considerations

### Alibaba Cloud OSS Pricing:
- Storage: ~¥0.12/GB/month (China regions)
- Traffic: ~¥0.50/GB (outbound)
- Requests: Free tier includes generous limits

### Firebase Storage Pricing:
- Storage: $0.026/GB/month
- Download: $0.12/GB
- Upload: Free

## Next Steps

1. **Database**: Consider setting up Alibaba Cloud RDS or Table Store for database operations
2. **Authentication**: You may want to add Alibaba Cloud authentication for Chinese users
3. **CDN**: Set up Alibaba Cloud CDN for faster image delivery in China
4. **Monitoring**: Set up monitoring and alerts in Alibaba Cloud Console

## Support

For issues:
- Alibaba Cloud: [Support Center](https://workorder-intl.console.aliyun.com/)
- Check logs in Alibaba Cloud Console → OSS → Logs

