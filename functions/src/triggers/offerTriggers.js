/**
 * Offer Triggers
 * Firestore triggers for intelligent offer distribution
 */

const {onDocumentCreated} = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");
const MatchingService = require("../services/matchingService");

const db = admin.firestore();

/**
 * When a new business offer is created, notify matching users
 * This is for C2B offers (business offering services to individuals)
 */
const onNewBusinessOffer = onDocumentCreated(
    "businessOffers/{offerId}",
    async (event) => {
      const offer = event.data.data();
      const offerId = event.params.offerId;

      console.log(`New business offer created: ${offerId}`);

      try {
        // Get the business details
        const businessDoc = await db.collection("businesses")
            .doc(offer.businessId)
            .get();

        if (!businessDoc.exists) {
          console.log("Business not found for offer");
          return;
        }

        const business = businessDoc.data();

        // Find matching users based on offer category and location
        const matchingUsers = await MatchingService.findMatchingUsers({
          category: business.category,
          location: business.location,
          radiusKm: 50,
          excludeUserIds: [offer.ownerId], // Don't notify the business owner
          limit: 30,
        });

        if (matchingUsers.length === 0) {
          console.log("No matching users found for offer");
          return;
        }

        // Send targeted notifications
        const notificationsSent = await MatchingService.notifyMatchedRecipients(
            matchingUsers,
            {
              type: "new_offer",
              title: `Special Offer from ${business.title}`,
              body: offer.title || `New offer available! ${offer.discountPercentage || ""}% off`,
              data: {
                offerId,
                businessId: offer.businessId,
                businessName: business.title,
                offerType: "business_offer",
              },
              senderId: offer.ownerId,
            },
        );

        console.log(`Sent ${notificationsSent} targeted notifications for business offer`);

        // Update offer with distribution stats
        await db.collection("businessOffers").doc(offerId).update({
          targetedReach: matchingUsers.length,
          notificationsSent,
          distributedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      } catch (error) {
        console.error("Error distributing business offer:", error);
      }
    },
);

/**
 * When a new B2B offer is created, notify the target business owner
 * Also suggest to similar businesses if appropriate
 */
const onNewB2BOffer = onDocumentCreated(
    "b2bOffers/{offerId}",
    async (event) => {
      const offer = event.data.data();
      const offerId = event.params.offerId;

      console.log(`New B2B offer created: ${offerId}`);

      try {
        // Primary notification to target business owner
        const now = admin.firestore.FieldValue.serverTimestamp();

        await db.collection("notifications").add({
          recipientId: offer.targetBusinessOwnerId,
          recipientType: "business",
          type: "b2b_offer",
          title: `Partnership Offer from ${offer.senderBusinessName}`,
          body: offer.title || `New ${offer.offerType} offer received`,
          data: {
            offerId,
            senderBusinessId: offer.senderBusinessId,
            senderBusinessName: offer.senderBusinessName,
            offerType: offer.offerType,
            proposedValue: offer.proposedValue,
          },
          senderId: offer.senderBusinessOwnerId,
          read: false,
          createdAt: now,
          priority: "high", // B2B offers are high priority
        });

        console.log(`Notified ${offer.targetBusinessOwnerId} of B2B offer`);

        // Update offer as delivered
        await db.collection("b2bOffers").doc(offerId).update({
          notificationDelivered: true,
          deliveredAt: now,
        });
      } catch (error) {
        console.error("Error processing B2B offer notification:", error);
      }
    },
);

/**
 * When a service request is created, find and notify matching businesses
 * This helps businesses discover customers looking for their services
 */
const onNewServiceRequestForMatching = onDocumentCreated(
    "serviceRequests/{requestId}",
    async (event) => {
      const request = event.data.data();
      const requestId = event.params.requestId;

      // Only process user-to-business requests (not B2B)
      if (request.requestType === "b2b") {
        console.log("Skipping B2B request for matching");
        return;
      }

      console.log(`Processing service request for matching: ${requestId}`);

      try {
        // If this is a general inquiry without a specific business,
        // find matching businesses and notify them
        if (!request.businessId || request.isGeneralInquiry) {
          const matchingBusinesses = await MatchingService.findMatchingBusinesses({
            category: request.category,
            subcategory: request.subcategory,
            location: request.userLocation,
            radiusKm: 30,
            minRating: 3.5,
            excludeBusinessIds: [],
            limit: 10,
          });

          if (matchingBusinesses.length > 0) {
            // Notify matching businesses about the inquiry
            const now = admin.firestore.FieldValue.serverTimestamp();
            const batch = db.batch();

            for (const business of matchingBusinesses.slice(0, 5)) {
              if (business.ownerId) {
                const notifRef = db.collection("notifications").doc();
                batch.set(notifRef, {
                  recipientId: business.ownerId,
                  recipientType: "business",
                  type: "service_inquiry",
                  title: "New Service Inquiry",
                  body: `Someone is looking for ${request.serviceName || request.category} services`,
                  data: {
                    requestId,
                    category: request.category,
                    serviceName: request.serviceName,
                    matchScore: business.matchScore,
                  },
                  read: false,
                  createdAt: now,
                });
              }
            }

            await batch.commit();
            console.log(`Notified ${matchingBusinesses.length} businesses of service inquiry`);
          }
        }
      } catch (error) {
        console.error("Error matching service request:", error);
      }
    },
);

module.exports = {
  onNewBusinessOffer,
  onNewB2BOffer,
  onNewServiceRequestForMatching,
};

