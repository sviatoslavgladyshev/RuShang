/*
  Migration helper (skeleton)
  - Exports Firestore collections and inserts into MySQL (RDS)
  - Usage: set GOOGLE_APPLICATION_CREDENTIALS for Firestore access and set DB env vars or functions.config().alibaba_db
  - This script is a best-effort starter and should be reviewed before running on production data.
*/

const admin = require('firebase-admin');
const Db = require('../src/services/dbService');
const fs = require('fs');

async function migrateUsers() {
  const db = admin.firestore();
  const usersSnap = await db.collection('users').get();
  console.log(`Found ${usersSnap.size} users in Firestore`);

  for (const doc of usersSnap.docs) {
    const data = doc.data();
    const id = doc.id;
    try {
      await Db.query('INSERT INTO users (id, phone, email, first_name, last_name, profile_image_url, account_type) VALUES (?, ?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE email=VALUES(email), first_name=VALUES(first_name), last_name=VALUES(last_name), profile_image_url=VALUES(profile_image_url), account_type=VALUES(account_type)', [
        id,
        data.phone || null,
        data.email || null,
        data.firstName || data.first_name || null,
        data.lastName || data.last_name || null,
        data.profileImageUrl || data.profile_image_url || null,
        data.accountType || data.account_type || 'individual',
      ]);
    } catch (err) {
      console.error('Failed to migrate user', id, err.message);
    }
  }
}

async function migrateStorageObjects() {
  // Placeholder: list Firebase Storage objects and copy to OSS using OSS SDK
  console.log('Storage migration is not implemented in this script. Use functions/scripts/migrate-storage-to-oss.js (TBD)');
}

async function main() {
  console.log('Starting Firestore -> MySQL migration (skeleton)');
  // Initialize Firebase admin if not already
  if (!admin.apps.length) {
    admin.initializeApp();
  }

  await migrateUsers();
  await migrateStorageObjects();
  console.log('Migration script finished');
}

if (require.main === module) {
  main().catch((err) => {
    console.error(err);
    process.exit(1);
  });
}
