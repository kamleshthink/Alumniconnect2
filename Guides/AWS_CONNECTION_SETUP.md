# AWS Connection Setup Guide - AlumniConnect

## 🎯 Overall Architecture

```
Frontend: https://d2uf0m4eyl0kyk.cloudfront.net (AWS CloudFront + S3)
   ↓
Backend: https://alumniconnectbackend.acebits.in (AWS EC2)
```

---

## ✅ Changes Already Made

### 1. Backend CORS Updated
**File:** `backend/src/server.js`

✓ Added CloudFront domain to allowed origins:
```javascript
const productionFrontends = [
  'https://alumniconnect.acebits.in',
  'https://d2uf0m4eyl0kyk.cloudfront.net' // AWS CloudFront domain
];
```

### 2. Frontend API Configuration Updated
**File:** `frontend/src/utils/constants.ts`

✓ Changed API endpoints to production backend:
```typescript
export const API_BASE_URL = import.meta.env.VITE_API_URL || 'https://alumniconnectbackend.acebits.in';
export const SOCKET_URL = import.meta.env.VITE_SOCKET_URL || 'https://alumniconnectbackend.acebits.in';
```

---

## 🚀 Deployment Steps

### **Step 1: Build Frontend**

```bash
cd frontend
npm install
npm run build
```

**Output:** `dist/` folder banegi

### **Step 2: Upload dist/ to AWS S3**

AWS S3 bucket ko update karne ke liye:

1. AWS Console → S3 → Aapka bucket select kro
2. `dist` folder ka sara content upload kro (index.html, assets/, etc.)
3. **Important:** Existing files delete kro pehle

**Command line se upload kro:**
```bash
# AWS CLI installed hona chahiye
aws s3 sync dist/ s3://your-bucket-name/ --delete

# Aur specific folder ke liye:
aws s3 cp dist/assets/ s3://your-bucket-name/assets/ --recursive
```

### **Step 3: CloudFront Cache Invalidation**

CloudFront cache clear karna padta hai taaki naya code load ho:

1. AWS Console → CloudFront
2. Distribution select kro
3. "Invalidations" tab → "Create Invalidation"
4. Path: `/*` (sab files invalidate ho jayengi)
5. "Create" click kro

**Command line se:**
```bash
aws cloudfront create-invalidation --distribution-id YOUR_DIST_ID --paths "/*"
```

---

## 📋 Backend Configuration (AWS EC2)

### Environment Variables (Backend)

Backend EC2 server par `.env` file mein ye set kro:

```env
# Frontend domains
CORS_ORIGIN=https://d2uf0m4eyl0kyk.cloudfront.net,https://alumniconnect.acebits.in
FRONTEND_URL=https://d2uf0m4eyl0kyk.cloudfront.net

# Database
MONGODB_URI=your_mongodb_uri

# Other configs
PORT=5000
NODE_ENV=production
```

### Backend Restart Kro
```bash
# SSH karke backend server par jao
ssh -i your-key.pem ec2-user@alumniconnectbackend.acebits.in

# Backend folder mein jao
cd /path/to/backend

# Dependencies install kro
npm install

# Server restart kro
npm start
# Ya aagar PM2 use kar rahe ho:
pm2 restart alumni-connect
```

---

## 🔧 Frontend Environment Variables

Frontend build ke liye `.env` ya `.env.production` file create kro:

```env
# Production API
VITE_API_URL=https://alumniconnectbackend.acebits.in
VITE_SOCKET_URL=https://alumniconnectbackend.acebits.in

# Cloudinary
VITE_CLOUDINARY_CLOUD_NAME=your_cloud_name
VITE_CLOUDINARY_UPLOAD_PRESET=your_preset

# Other configs
VITE_ACE_WEBSITE_URL=https://acebits.in
VITE_RAZORPAY_KEY=your_key
```

---

## 🧪 Testing Connection

### 1. Frontend se Backend ko call karo
Browser console mein jao aur check kro:
```javascript
// Any API call test kro
fetch('https://alumniconnectbackend.acebits.in/api/users')
  .then(r => r.json())
  .then(d => console.log(d))
  .catch(e => console.error('Error:', e));
```

### 2. CORS Error Check
Agar CORS error aaye:
- Browser DevTools → Network tab → Aapka request dekho
- Response headers mein `Access-Control-Allow-Origin` check kro
- Agar `d2uf0m4eyl0kyk.cloudfront.net` nahi hai, to backend CORS update karna padega

### 3. Backend Health Check
```bash
curl https://alumniconnectbackend.acebits.in/api/health
```

---

## 📂 AWS S3 & CloudFront Structure

### S3 Bucket Structure:
```
s3://your-bucket/
├── index.html
├── assets/
│   ├── js/
│   ├── css/
│   └── images/
├── favicon.ico
└── manifest.json
```

### CloudFront Settings:
- **Origin:** S3 bucket
- **Alternate Domain Names:** d2uf0m4eyl0kyk.cloudfront.net
- **Default Root Object:** index.html
- **Error Responses:** 
  - 403 → /index.html (SPA routing ke liye)
  - 404 → /index.html (SPA routing ke liye)

---

## 🔐 Security Checklist

- [ ] Backend CORS configured correctly ✓
- [ ] Frontend API URLs updated ✓
- [ ] HTTPS enabled on both domains ✓
- [ ] Environment variables secure hain (ECB server par)
- [ ] S3 bucket public access allowed hai
- [ ] CloudFront SSL/TLS enabled hai
- [ ] Backend .env file ECB server par secure rakha hai

---

## 🆘 Common Issues & Fixes

### Issue 1: CORS Error - "Not allowed by CORS"
**Solution:**
- Backend CORS origins check kro
- `console.log()` se dekh ki kaun-sa domain block ho raha hai
- Backend restart kro

### Issue 2: 404 on Frontend Refresh
**Solution:**
- CloudFront error responses configure kro
- 404 → /index.html set kro (SPA routing)

### Issue 3: Old Content Show Ho Raha Hai
**Solution:**
- CloudFront invalidation create kro
- Browser cache clear kro (`Ctrl+Shift+Del`)

### Issue 4: Backend Connection Timeout
**Solution:**
- AWS Security Group check kro - port 443 (HTTPS) open hona chahiye
- Backend server running check kro: `pm2 status`

### Issue 5: Images/Assets Not Loading
**Solution:**
- S3 bucket public access check kro
- CloudFront origin access identity configure kro
- CORS policy S3 par bhi set kro

---

## 📊 Deployment Checklist

- [ ] Frontend build successful - `npm run build`
- [ ] `dist/` folder size check (size reasonable hona chahiye)
- [ ] S3 upload successful
- [ ] CloudFront invalidation complete
- [ ] Backend CORS updated
- [ ] Backend environment variables set
- [ ] Backend restart done
- [ ] Test API call working
- [ ] Frontend fully loaded aur interactive hai
- [ ] Console mein koi critical error nahi hai

---

## 🎯 Next Steps

1. **Frontend Build & Deploy:**
   ```bash
   npm run build
   aws s3 sync dist/ s3://your-bucket/ --delete
   aws cloudfront create-invalidation --distribution-id YOUR_ID --paths "/*"
   ```

2. **Backend Verify:**
   ```bash
   ssh into EC2 instance
   pm2 restart alumni-connect
   Check logs: pm2 logs alumni-connect
   ```

3. **Test Connection:**
   - Frontend URL open kro
   - Console mein API calls working hain check kro
   - Different pages test kro

---

## 📞 Support & Debugging

**Logs check karne ke liye:**

Backend:
```bash
ssh -i key.pem ec2-user@alumniconnectbackend.acebits.in
pm2 logs alumni-connect
```

Frontend (Browser):
- F12 → Console tab → Errors dekho
- Network tab → API calls status check kro

---

**Created:** January 22, 2026
**Status:** ✅ Ready for Deployment
