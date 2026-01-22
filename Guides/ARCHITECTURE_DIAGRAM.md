# 🎯 AlumniConnect Architecture Diagram & Connections

## 📊 Complete System Architecture

```
┌───────────────────────────────────────────────────────────────────────────┐
│                          USER'S WEB BROWSER                               │
│                                                                           │
│    https://d2uf0m4eyl0kyk.cloudfront.net (CloudFront URL)               │
│                           ▼                                               │
│    ┌────────────────────────────────────────────────────────────┐        │
│    │                                                            │        │
│    │    React Frontend Application                             │        │
│    │    - Login Page                                           │        │
│    │    - Dashboard                                            │        │
│    │    - Profile, Posts, Events, etc.                         │        │
│    │                                                            │        │
│    └────────────────────────────────────────────────────────────┘        │
│                           ▼                                               │
│    CORS Check: Is origin allowed? ✅                                     │
│    (CloudFront domain is whitelisted)                                    │
│                           ▼                                               │
│    API Calls to Backend:                                                 │
│    fetch('https://alumniconnectbackend.acebits.in/api/...')             │
│                           ▼                                               │
└───────────────────────────────────────────────────────────────────────────┘
                              │ HTTPS
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                                                                         │
│              ☁️  AWS CLOUD INFRASTRUCTURE                              │
│                                                                         │
│  ┌──────────────────────────────┐    ┌──────────────────────────┐    │
│  │   CloudFront CDN             │    │   S3 Bucket (Frontend)   │    │
│  │                              │    │                          │    │
│  │ Domain:                      │    │ ✅ index.html            │    │
│  │ d2uf0m4eyl0kyk              │    │ ✅ /assets/*.js          │    │
│  │ .cloudfront.net              │    │ ✅ /assets/*.css         │    │
│  │                              │    │ ✅ /assets/images/       │    │
│  │ ✅ Global Edge Locations     │◄──│ ✅ service-worker.js     │    │
│  │ ✅ Caching Enabled           │    │ ✅ manifest.json         │    │
│  │ ✅ SSL/TLS (HTTPS)           │    │ ✅ robots.txt            │    │
│  │ ✅ Gzip Compression          │    │ ✅ sitemap.xml           │    │
│  │                              │    │                          │    │
│  └──────────────────────────────┘    └──────────────────────────┘    │
│                                                                         │
│  ┌──────────────────────────────────────────────────────────────────┐ │
│  │         API Requests from Frontend                              │ │
│  │  to Backend: POST /api/auth/login                              │ │
│  │             POST /api/posts                                    │ │
│  │             GET /api/users                                     │ │
│  │             etc...                                              │ │
│  │                           ▼                                     │ │
│  └──────────────────────────────────────────────────────────────────┘ │
│                                                                         │
│                        INTERNET                                         │
│                           ▼                                             │
│  ┌──────────────────────────────────────────────────────────────────┐ │
│  │                      EC2 Instance (Backend)                      │ │
│  │                                                                  │ │
│  │  Domain: alumniconnectbackend.acebits.in                        │ │
│  │  Port: 443 (HTTPS)                                              │ │
│  │                                                                  │ │
│  │  ┌────────────────────────────────────────────────────────┐    │ │
│  │  │  Node.js + Express Server                             │    │ │
│  │  │                                                        │    │ │
│  │  │  Routes:                                              │    │ │
│  │  │  • POST /api/auth/login        ✅ CORS Check          │    │ │
│  │  │  • POST /api/auth/register     ✅ Token Validation    │    │ │
│  │  │  • GET /api/users              ✅ Auth Middleware     │    │ │
│  │  │  • POST /api/posts             ✅ File Upload         │    │ │
│  │  │  • GET /api/posts              ✅ Database Query      │    │ │
│  │  │  • POST /api/messages          ✅ Real-time Updates   │    │ │
│  │  │  • GET /api/events                                    │    │ │
│  │  │  • GET /api/opportunities                             │    │ │
│  │  │  ... and more                                          │    │ │
│  │  │                                                        │    │ │
│  │  │  CORS Configuration:                                  │    │ │
│  │  │  ✅ https://d2uf0m4eyl0kyk.cloudfront.net             │    │ │
│  │  │  ✅ https://alumniconnect.acebits.in                  │    │ │
│  │  │  ✅ http://localhost:5173 (dev)                       │    │ │
│  │  │                                                        │    │ │
│  │  └────────────────────────────────────────────────────────┘    │ │
│  │                           ▼                                     │ │
│  │  ┌────────────────────────────────────────────────────────┐    │ │
│  │  │  Database Connection                                  │    │ │
│  │  │                                                        │    │ │
│  │  │  MongoDB (External Service)                           │    │ │
│  │  │  • Users Collection                                   │    │ │
│  │  │  • Posts Collection                                   │    │ │
│  │  │  • Messages Collection                                │    │ │
│  │  │  • Events Collection                                  │    │ │
│  │  │  • Notifications Collection                           │    │ │
│  │  │  ... more collections                                 │    │ │
│  │  │                                                        │    │ │
│  │  └────────────────────────────────────────────────────────┘    │ │
│  │                           ▼                                     │ │
│  │  ┌────────────────────────────────────────────────────────┐    │ │
│  │  │  External Services (Integrations)                     │    │ │
│  │  │                                                        │    │ │
│  │  │  • Firebase (Authentication & Messaging)              │    │ │
│  │  │  • Cloudinary (Image Storage & CDN)                   │    │ │
│  │  │  • SendGrid/Gmail (Email)                             │    │ │
│  │  │  • Razorpay (Payments)                                │    │ │
│  │  │  • Google OAuth (Social Login)                        │    │ │
│  │  │                                                        │    │ │
│  │  └────────────────────────────────────────────────────────┘    │ │
│  │                                                                  │ │
│  └──────────────────────────────────────────────────────────────────┘ │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Connection Points & Flow

### **1. Frontend → Backend API Calls**

```javascript
// Frontend (running at CloudFront URL)
const response = await fetch(
  'https://alumniconnectbackend.acebits.in/api/auth/login',
  {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer token_here'
    },
    body: JSON.stringify({ email, password })
  }
);

// Backend receives request
// ✅ Step 1: Check CORS (Origin: https://d2uf0m4eyl0kyk.cloudfront.net)
// ✅ Step 2: Parse request body
// ✅ Step 3: Validate input
// ✅ Step 4: Query MongoDB
// ✅ Step 5: Generate JWT token
// ✅ Step 6: Send response back
```

---

### **2. CORS Verification Flow**

```
Frontend Request from: https://d2uf0m4eyl0kyk.cloudfront.net
                        ▼
                   Browser adds:
                   Origin: https://d2uf0m4eyl0kyk.cloudfront.net
                        ▼
        Sent to: https://alumniconnectbackend.acebits.in
                        ▼
        Backend CORS Middleware Checks:
        ✅ Is origin in allowedOrigins list?
           - https://d2uf0m4eyl0kyk.cloudfront.net ← YES ✅
           - https://alumniconnect.acebits.in
           - http://localhost:5173 (dev)
                        ▼
        Returns Response with:
        Access-Control-Allow-Origin: https://d2uf0m4eyl0kyk.cloudfront.net
        Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS
        Access-Control-Allow-Headers: Content-Type, Authorization
                        ▼
        Browser receives response ✅
        Script can access response data ✅
```

---

### **3. Deployment Flow**

```
LOCAL DEVELOPMENT
│
└─ npm run build
   └─ Creates dist/ folder
      └─ Contains optimized HTML, JS, CSS
         └─ Minified & optimized for production

S3 UPLOAD
│
└─ aws s3 sync dist/ s3://bucket/
   └─ Uploads all files to S3
      └─ Files now in cloud storage

CLOUDFRONT DISTRIBUTION
│
└─ aws cloudfront create-invalidation
   └─ Clears cache
      └─ New files served immediately
         └─ Cache refreshed globally

USER ACCESSES
│
└─ Browser: https://d2uf0m4eyl0kyk.cloudfront.net
   └─ CDN delivers files from nearest edge location
      └─ Page loads fast globally
         └─ API calls to backend
            └─ Data displays
```

---

## 📡 Data Flow Examples

### **Example 1: User Login**

```
1. User enters email/password
   ▼
2. Frontend: POST to /api/auth/login
   ▼
3. Backend: Validate credentials
   ▼
4. Database: Query users collection
   ▼
5. Backend: Generate JWT token
   ▼
6. Return: { token, user, success }
   ▼
7. Frontend: Store token in localStorage
   ▼
8. Redirect to Dashboard
```

### **Example 2: Create Post**

```
1. User clicks "Create Post"
   ▼
2. Frontend: Upload image to Cloudinary
   ▼
3. Frontend: POST /api/posts with imageUrl
   ▼
4. Backend: Validate request + auth token
   ▼
5. Backend: Save post to MongoDB
   ▼
6. Backend: Create notification for followers
   ▼
7. Return: { postId, success }
   ▼
8. Frontend: Update feed, show new post
```

### **Example 3: Load Messages**

```
1. User opens Messages page
   ▼
2. Frontend: GET /api/messages/conversations
   ▼
3. Backend: Query MongoDB for conversations
   ▼
4. Return: List of conversations
   ▼
5. Frontend: GET /api/messages/:conversationId
   ▼
6. Backend: Fetch all messages from conversation
   ▼
7. Return: Array of messages
   ▼
8. Frontend: Display messages with real-time updates via Socket.io
```

---

## 🔐 Security Layers

```
┌─ Frontend (HTTPS only)
│  └─ Credentials stored securely
│     └─ CSRF tokens in requests
│        └─ XSS prevention

├─ CloudFront (HTTPS + CDN)
│  └─ SSL/TLS encryption
│     └─ DDoS protection (AWS Shield)
│        └─ Geographic distribution

├─ Backend (HTTPS + Auth)
│  └─ CORS validation
│     └─ JWT token verification
│        └─ Input validation
│           └─ Rate limiting

├─ Database (Credentials protected)
│  └─ MongoDB auth required
│     └─ IP whitelist
│        └─ Encrypted at rest
│           └─ Encrypted in transit

└─ External Services (OAuth, API Keys)
   └─ Secure credential storage
      └─ Environment variables
         └─ Access control
            └─ Rate limiting
```

---

## 🚀 Performance Optimization

```
Frontend Optimization:
├─ CloudFront Caching
│  └─ Edge locations worldwide
│     └─ Gzip compression enabled
│        └─ Cache-Control headers

├─ Code Optimization
│  └─ Minified JS/CSS
│     └─ Code splitting
│        └─ Lazy loading

└─ Asset Optimization
   └─ Image optimization
      └─ Font optimization
         └─ Service Worker caching

Backend Optimization:
├─ Connection pooling
├─ Query optimization
├─ Response caching
├─ Compression middleware
└─ Load balancing (if needed)
```

---

## 📊 Request-Response Example

### **HTTP Request**
```
POST /api/auth/login HTTP/1.1
Host: alumniconnectbackend.acebits.in
Content-Type: application/json
Origin: https://d2uf0m4eyl0kyk.cloudfront.net
Authorization: Bearer eyJhbGc...

{
  "email": "user@example.com",
  "password": "hashed_password"
}
```

### **HTTP Response**
```
HTTP/1.1 200 OK
Access-Control-Allow-Origin: https://d2uf0m4eyl0kyk.cloudfront.net
Access-Control-Allow-Methods: GET, POST, PUT, DELETE
Access-Control-Allow-Headers: Content-Type, Authorization
Content-Type: application/json
Content-Length: 500
Cache-Control: no-cache

{
  "success": true,
  "token": "eyJhbGc...",
  "user": {
    "id": "user123",
    "email": "user@example.com",
    "name": "John Doe",
    "role": "alumni"
  }
}
```

---

## ✅ Verification Checklist

**Frontend:**
- [ ] Loads at https://d2uf0m4eyl0kyk.cloudfront.net
- [ ] No console errors
- [ ] Assets load (JS, CSS, images)
- [ ] API calls successful
- [ ] Login works
- [ ] Data displays

**Backend:**
- [ ] Running on EC2
- [ ] Responding to requests
- [ ] CORS headers present
- [ ] Database connected
- [ ] Authentication working
- [ ] All endpoints functional

**AWS Services:**
- [ ] S3 bucket contains dist files
- [ ] CloudFront distribution active
- [ ] CloudFront cache working
- [ ] EC2 instance running
- [ ] Security groups configured
- [ ] SSL certificates valid

---

**Architecture Built:** January 22, 2026  
**Status:** ✅ Production Ready
**Scalability:** AWS Free Tier + Growth Ready
