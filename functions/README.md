# Orienta Backend API

Firebase Cloud Functions-based backend API for the Orienta app.

## Project Structure

```
functions/
├── src/
│   ├── index.js              # Main entry point, Express app setup
│   ├── controllers/          # HTTP request handlers
│   │   ├── businessController.js
│   │   ├── categoryController.js
│   │   ├── chatController.js
│   │   ├── notificationController.js
│   │   ├── serviceRequestController.js
│   │   └── userController.js
│   ├── services/             # Business logic layer
│   │   ├── businessService.js
│   │   ├── categoryService.js
│   │   ├── chatService.js
│   │   ├── notificationService.js
│   │   ├── serviceRequestService.js
│   │   └── userService.js
│   ├── routes/               # API route definitions
│   │   ├── businessRoutes.js
│   │   ├── categoryRoutes.js
│   │   ├── chatRoutes.js
│   │   ├── notificationRoutes.js
│   │   ├── serviceRequestRoutes.js
│   │   └── userRoutes.js
│   ├── middleware/           # Express middleware
│   │   └── auth.js           # Firebase Auth verification
│   └── triggers/             # Firestore triggers
│       ├── chatTriggers.js   # Real-time chat notifications
│       └── serviceRequestTriggers.js
├── scripts/
│   └── populate-data.js      # Database population script
├── package.json
└── README.md
```

## API Endpoints

### Health Check
- `GET /api/health` - API health check

### Businesses
- `GET /api/businesses` - Get all businesses (with filters)
- `GET /api/businesses/search?q=query` - Search businesses
- `GET /api/businesses/my` - Get current user's businesses 🔒
- `GET /api/businesses/:id` - Get business by ID
- `GET /api/businesses/:id/services` - Get business services
- `POST /api/businesses` - Create a business 🔒
- `PUT /api/businesses/:id` - Update a business 🔒
- `DELETE /api/businesses/:id` - Delete a business 🔒
- `POST /api/businesses/:id/services` - Add a service 🔒

### Categories
- `GET /api/categories` - Get all categories
- `GET /api/categories/:id` - Get category by ID
- `GET /api/categories/:id/subcategories` - Get subcategories

### Chats
- `POST /api/chats` - Create or get chat with business 🔒
- `GET /api/chats` - Get user's chats 🔒
- `GET /api/chats/unread-count` - Get unread message count 🔒
- `GET /api/chats/:id` - Get chat by ID 🔒
- `GET /api/chats/:id/messages` - Get chat messages 🔒
- `POST /api/chats/:id/messages` - Send a message 🔒
- `PUT /api/chats/:id/read` - Mark messages as read 🔒
- `DELETE /api/chats/:id` - Archive a chat 🔒

### Service Requests
- `POST /api/service-requests` - Create a request 🔒
- `GET /api/service-requests` - Get user's requests 🔒
- `GET /api/service-requests/pending-count` - Get pending count 🔒
- `GET /api/service-requests/:id` - Get request by ID 🔒
- `PUT /api/service-requests/:id/accept` - Accept request (business) 🔒
- `PUT /api/service-requests/:id/reject` - Reject request (business) 🔒
- `PUT /api/service-requests/:id/cancel` - Cancel request 🔒
- `PUT /api/service-requests/:id/start` - Start progress (business) 🔒
- `PUT /api/service-requests/:id/complete` - Complete request (business) 🔒
- `POST /api/service-requests/:id/notes` - Add note to request 🔒

### Notifications
- `GET /api/notifications` - Get user's notifications 🔒
- `GET /api/notifications/unread-count` - Get unread count 🔒
- `PUT /api/notifications/read-all` - Mark all as read 🔒
- `PUT /api/notifications/:id/read` - Mark as read 🔒
- `DELETE /api/notifications/:id` - Delete notification 🔒
- `POST /api/notifications/register-token` - Register FCM token 🔒
- `POST /api/notifications/unregister-token` - Unregister FCM token 🔒

### Users
- `GET /api/users/me` - Get current user profile 🔒
- `PUT /api/users/me` - Update profile 🔒
- `GET /api/users/me/business` - Get user's business profile 🔒
- `GET /api/users/me/stats` - Get user statistics 🔒
- `GET /api/users/:id` - Get public profile

🔒 = Requires authentication (Bearer token)

## Authentication

Protected endpoints require a Firebase ID token in the Authorization header:

```
Authorization: Bearer <firebase-id-token>
```

## Firestore Triggers

The API includes Firestore triggers for real-time functionality:

### Chat Triggers
- `onNewMessage` - Sends push notification when a new message is created
- `onMessageRead` - Updates read receipts

### Service Request Triggers
- `onNewServiceRequest` - Notifies business owner of new requests
- `onServiceRequestStatusChange` - Notifies user of status changes

## Setup

### Prerequisites
- Node.js 20+
- Firebase CLI installed and logged in
- Firebase project configured

### Installation

```bash
cd functions
npm install
```

### Populate Sample Data

```bash
npm run populate-data
```

### Local Development

```bash
# Start Firebase emulators
npm run serve
```

### Deploy

```bash
# Deploy functions only
npm run deploy

# Deploy from project root (includes rules)
cd ..
firebase deploy
```

## Environment Variables

The API uses Firebase Admin SDK which automatically authenticates using:
- Application Default Credentials (when running locally with `gcloud auth application-default login`)
- Service Account credentials (in production on Firebase)

## Response Format

All API responses follow this format:

```json
{
  "success": true,
  "data": { ... }
}
```

Error responses:

```json
{
  "success": false,
  "error": "Error message"
}
```

## Query Parameters

### Businesses
- `category` - Filter by category
- `isPopular=true` - Get popular businesses
- `isFeatured=true` - Get featured businesses
- `isRecommended=true` - Get recommended businesses
- `limit` - Limit results (default: 50)

### Chats
- `type=user|business` - Get chats as user or business owner

### Service Requests
- `type=user|business` - Get requests as user or business owner
- `status` - Filter by status (pending, accepted, etc.)

### Notifications
- `unreadOnly=true` - Get only unread notifications
- `limit` - Limit results (default: 50)

