/**
 * Firebase Cloud Function to send verification emails
 *
 * Deploy this function to send emails when a document is created
 * in email_send_requests collection
 */

const {onDocumentCreated} = require("firebase-functions/v2/firestore");
const {defineString, defineSecret} = require("firebase-functions/params");
const nodemailer = require("nodemailer");

// Define email configuration parameters (modern API)
// Use secrets for sensitive data like passwords
const emailUser = defineString("EMAIL_USER");
const emailPassword = defineSecret("EMAIL_PASSWORD");

// Configure your email service (Gmail example)
// Note: transporter is created inside the function to access secrets
let transporter = null;

/**
 * Get or create the email transporter
 * @return {Object} Nodemailer transporter instance
 */
function getTransporter() {
  if (!transporter) {
    transporter = nodemailer.createTransport({
      service: "gmail",
      auth: {
        user: emailUser.value(),
        pass: emailPassword.value(),
      },
    });
  }
  return transporter;
}

exports.sendVerificationEmail = onDocumentCreated(
    {
      document: "email_send_requests/{requestId}",
      secrets: [emailPassword],
    },
    async (event) => {
      const data = event.data.data();
      const {to, code, type} = data;

      if (type !== "verification") {
        return null;
      }

      const mailTransporter = getTransporter();

      const mailOptions = {
        from: "your-app@example.com",
        to: to,
        subject: "Your Verification Code",
        html: `
          <div style="font-family: Arial, sans-serif;
            max-width: 600px; margin: 0 auto;">
            <h2>Verification Code</h2>
            <p>Your verification code is:</p>
            <div style="background: #f4f4f4; padding: 20px;
              text-align: center; font-size: 32px;
              font-weight: bold; letter-spacing: 8px;
              margin: 20px 0;">
              ${code}
            </div>
            <p>This code will expire in 10 minutes.</p>
            <p>If you didn't request this code,
              please ignore this email.</p>
          </div>
        `,
      };

      try {
        await mailTransporter.sendMail(mailOptions);
        console.log("Email sent successfully to:", to);

        // Delete the request document after sending
        await event.data.ref.delete();

        return null;
      } catch (error) {
        console.error("Error sending email:", error);
        throw error;
      }
    },
);
