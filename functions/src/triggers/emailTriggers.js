/**
 * Email Triggers
 * Firestore triggers for sending emails
 */

const {onDocumentCreated} = require("firebase-functions/v2/firestore");
const {defineString, defineSecret} = require("firebase-functions/params");
const functions = require("firebase-functions");
const nodemailer = require("nodemailer");
const admin = require("firebase-admin");

// Define email configuration parameters
// Try new params API first, fallback to old config API
const emailUserParam = defineString("EMAIL_USER", {
  default: "glsvyatoslav@gmail.com",
  description: "Email address to send from",
});
const emailPasswordSecret = defineSecret("EMAIL_PASSWORD");

// Helper to get email user (new API or old config)
function getEmailUser() {
  const newUser = emailUserParam.value();
  if (newUser) return newUser;

  // Fallback to old config
  try {
    const oldConfig = functions.config().email;
    if (oldConfig && oldConfig.user) {
      return oldConfig.user;
    }
  } catch (e) {
    // Old config not available
  }

  return "";
}

// Helper to get email password (new API or old config)
function getEmailPassword() {
  try {
    const newPassword = emailPasswordSecret.value();
    if (newPassword) return newPassword;
  } catch (e) {
    // New secret not available
  }

  // Fallback to old config
  try {
    const oldConfig = functions.config().email;
    if (oldConfig && oldConfig.password) {
      return oldConfig.password;
    }
  } catch (e) {
    // Old config not available
  }

  return "";
}

/**
 * Email translations
 */
const emailTranslations = {
  en: {
    subject: "Your Verification Code",
    title: "Verification Code",
    body: "Your verification code is:",
    expires: "This code will expire in 10 minutes.",
    ignore: "If you didn't request this code, please ignore this email.",
  },
  ru: {
    subject: "Ваш код подтверждения",
    title: "Код подтверждения",
    body: "Ваш код подтверждения:",
    expires: "Этот код действителен в течение 10 минут.",
    ignore: "Если вы не запрашивали этот код, проигнорируйте это письмо.",
  },
  zh: {
    subject: "您的验证码",
    title: "验证码",
    body: "您的验证码是：",
    expires: "此验证码将在10分钟后过期。",
    ignore: "如果您没有请求此验证码，请忽略此邮件。",
  },
};

/**
 * Get email translations for a language
 * @param {string} lang - Language code (en, ru, zh)
 * @return {Object} Translation object
 */
function getEmailTranslations(lang) {
  return emailTranslations[lang] || emailTranslations.en;
}

/**
 * Get or create the email transporter
 * @return {Object} Nodemailer transporter instance
 */
function getTransporter() {
  const user = getEmailUser();
  const password = getEmailPassword();

  if (!user || !password) {
    console.warn("⚠️ Email credentials not configured. Emails will not be sent.");
    console.warn("   Set EMAIL_USER and EMAIL_PASSWORD in Firebase Console");
    console.warn(`   Current user: ${user ? "set" : "not set"}, password: ${password ? "set" : "not set"}`);
    return null;
  }

  return nodemailer.createTransport({
    service: "gmail",
    auth: {
      user: user,
      pass: password,
    },
  });
}

/**
 * Triggered when a document is created in email_send_requests collection
 * Sends verification emails
 */
exports.sendVerificationEmail = onDocumentCreated(
    {
      document: "email_send_requests/{requestId}",
      secrets: [emailPasswordSecret],
    },
    async (event) => {
      const data = event.data.data();
      const {to, code, type, language} = data;

      if (type !== "verification") {
        console.log(`Skipping email send request - type is ${type}, not 'verification'`);
        return null;
      }

      if (!to || !code) {
        console.error("Missing 'to' or 'code' in email send request");
        return null;
      }

      // Get user's language preference
      // First check if language is in the request, then try to find user by email
      let userLanguage = language || "en";
      if (!language) {
        try {
          // Try to find user by email to get their language preference
          const usersSnapshot = await admin.firestore()
              .collection("users")
              .where("email", "==", to)
              .limit(1)
              .get();

          if (!usersSnapshot.empty) {
            const userData = usersSnapshot.docs[0].data();
            userLanguage = userData.language || "en";
          }
        } catch (error) {
          console.warn("Could not fetch user language, using default:", error);
        }
      }

      // Ensure language is supported, fallback to English
      if (!["en", "ru", "zh"].includes(userLanguage)) {
        userLanguage = "en";
      }

      const translations = getEmailTranslations(userLanguage);

      const mailTransporter = getTransporter();
      if (!mailTransporter) {
        console.error("⚠️ Cannot send email - transporter not configured");
        // Don't throw error, just log it so the request document can be cleaned up
        await event.data.ref.delete();
        return null;
      }

      const mailOptions = {
        from: getEmailUser() || "noreply@orienta.com",
        to: to,
        subject: translations.subject,
        html: `
          <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;">
            <h2 style="color: #333;">${translations.title}</h2>
            <p>${translations.body}</p>
            <div style="background: #f4f4f4; padding: 20px; text-align: center; 
                        font-size: 32px; font-weight: bold; letter-spacing: 8px; 
                        margin: 20px 0; border-radius: 8px;">
              ${code}
            </div>
            <p style="color: #666;">${translations.expires}</p>
            <p style="color: #666; font-size: 14px;">
              ${translations.ignore}
            </p>
          </div>
        `,
        text: `${translations.body} ${code}\n\n` +
            `${translations.expires}\n\n` +
            `${translations.ignore}`,
      };

      try {
        await mailTransporter.sendMail(mailOptions);
        console.log(`✅ Email sent successfully to: ${to}`);

        // Delete the request document after sending
        await event.data.ref.delete();
        return null;
      } catch (error) {
        console.error(
            `❌ Error sending email to ${to}:`,
            error,
        );
        // Don't throw error - just log it
        // The document will remain and can be retried manually if needed
        return null;
      }
    },
);

