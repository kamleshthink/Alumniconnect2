# 🚀 Quick Deployment Reference - AlumniConnect AWS

## 📍 Current Status

```
✅ Backend: https://alumniconnectbackend.acebits.in (AWS EC2)
✅ Frontend: https://d2uf0m4eyl0kyk.cloudfront.net (AWS CloudFront + S3)
✅ CORS Updated: CloudFront domain allowed
✅ API URLs Updated: Frontend pointing to backend
```

---

## ⚡ Quick Start - Frontend Deployment

### Option 1: PowerShell (Windows) - Recommended
```powershell
# Run PowerShell as Administrator

# Go to project directory
cd c:\Users\HP\Downloads\Alumniconnect2-main\Alumniconnect2-main

# Set your AWS details in the script first:
# Edit deploy-aws.ps1 and set:
#   $BucketName = "your-s3-bucket-name"
#   $CloudFrontDistId = "your-cloudfront-distribution-id"

# Run deployment
.\deploy-aws.ps1
```

### Option 2: Manual Steps (If script doesn't work)
```bash
# 1. Build
cd frontend
npm install
npm run build

# 2. Upload to S3
cd ..
aws s3 sync frontend/dist/ s3://your-bucket/ --delete

# 3. Invalidate CloudFront
aws cloudfront create-invalidation --distribution-id YOUR_ID --paths "/*"
```

---

## 🔧 Configuration Files Updated

| File | Changes |
|------|---------|
| `backend/src/server.js` | ✅ Added CloudFront domain to CORS |
| `frontend/src/utils/constants.ts` | ✅ Backend URL changed to production |
| `frontend/.env.production` | ✅ API endpoints updated |
| `backend/.env.production.example` | ✅ Created example config |

---

## 📝 AWS Configuration You Need

### 1. S3 Bucket
- **Purpose:** Store frontend files (HTML, CSS, JS)
- **Public Access:** Required
- **Static Hosting:** Enabled

### 2. CloudFront Distribution
- **Origin:** Your S3 bucket
- **Domain:** d2uf0m4eyl0kyk.cloudfront.net
- **SSL/TLS:** Enabled
- **Error Responses:**
  - 403 → /index.html (SPA routing)
  - 404 → /index.html (SPA routing)

### 3. EC2 Instance (Backend)
- **Running:** Node.js backend
- **Domain:** alumniconnectbackend.acebits.in
- **Port:** 443 (HTTPS)
- **Security Group:** Port 443 open

---

## 🧪 Verify Connection

### 1. Check Backend is Running
```bash
curl https://alumniconnectbackend.acebits.in/api/health
# Should return: { "status": "ok" }
```

### 2. Test CORS
Open browser console and run:
```javascript
fetch('https://alumniconnectbackend.acebits.in/api/users', {
  headers: { 'Authorization': 'Bearer dummy_token' }
})
.then(r => r.json())
.then(d => console.log('✅ Success:', d))
.catch(e => console.error('❌ Error:', e.message))
```

### 3. Check Frontend Loads
- Visit: https://d2uf0m4eyl0kyk.cloudfront.net
- Should load and show no CORS errors in console

---

## 📋 Pre-Deployment Checklist

- [ ] Backend is running on EC2: `pm2 status`
- [ ] Backend CORS has CloudFront domain
- [ ] Frontend .env.production has correct backend URL
- [ ] AWS credentials configured locally: `aws configure`
- [ ] S3 bucket exists and is public
- [ ] CloudFront distribution is active
- [ ] SSL certificates are valid

---

## ⚠️ Important Configuration Variables

### Get Your AWS Info

```bash
# Find S3 bucket name
aws s3 ls

# Find CloudFront distribution ID
aws cloudfront list-distributions --query 'DistributionList.Items[*].{DomainName:DomainName,Id:Id}' --output table
```

### Update Scripts
Before running deploy-aws.ps1 or deploy-aws.sh:

1. Open the script file
2. Find these lines:
   ```powershell
   $BucketName = "your-s3-bucket-name"
   $CloudFrontDistId = "your-distribution-id"
   ```
3. Replace with actual values from AWS console

---

## 🔄 Full Deployment Flow

```
┌─────────────────────────────────────────────┐
│  1. npm run build (Frontend)                │
│     Creates dist/ folder                    │
└──────────────┬──────────────────────────────┘
               │
┌──────────────▼──────────────────────────────┐
│  2. aws s3 sync dist/ to S3                 │
│     Uploads all frontend files              │
└──────────────┬──────────────────────────────┘
               │
┌──────────────▼──────────────────────────────┐
│  3. CloudFront invalidation                 │
│     Clears cache, shows new version         │
└──────────────┬──────────────────────────────┘
               │
┌──────────────▼──────────────────────────────┐
│  ✅ Live on https://d2uf0m4eyl0kyk...      │
│     Frontend + Backend connected!           │
└─────────────────────────────────────────────┘
```

---

## 📊 Troubleshooting

### Problem: "CORS error" in browser console
```
Solution:
1. Check backend CORS configuration
2. Verify CloudFront domain in backend
3. Restart backend: pm2 restart alumni-connect
```

### Problem: Old content still showing
```
Solution:
1. Create new CloudFront invalidation
2. Clear browser cache (Ctrl+Shift+Del)
3. Hard refresh (Ctrl+Shift+R)
```

### Problem: 404 on page refresh
```
Solution:
1. CloudFront → Error Responses
2. Set 404 error → /index.html
3. Set 403 error → /index.html
```

### Problem: Build fails
```
Solution:
1. Delete node_modules: rm -r node_modules
2. Clear npm cache: npm cache clean --force
3. Reinstall: npm install
4. Rebuild: npm run build
```

---

## 🔐 Security Notes

- ✅ Never commit `.env` files with secrets
- ✅ Use `.env.example` for sensitive configs
- ✅ Backend is behind CORS - API calls from frontend only
- ✅ Credentials stored in EC2 environment, not in code
- ✅ CloudFront distribution SSL/TLS enabled
- ✅ S3 bucket not directly accessible

---

## 📞 Key Commands Reference

```bash
# Build frontend
npm run build

# Upload to S3
aws s3 sync frontend/dist/ s3://bucket-name/ --delete

# Invalidate CloudFront
aws cloudfront create-invalidation --distribution-id ID --paths "/*"

# Check backend running
pm2 status

# View backend logs
pm2 logs alumni-connect

# SSH to backend
ssh -i key.pem ec2-user@alumniconnectbackend.acebits.in

# Restart backend
pm2 restart alumni-connect
```

---

## ✨ What's Connected Now

1. **Frontend to Backend:** ✅
   - Frontend calls: `https://alumniconnectbackend.acebits.in/api/*`
   - Backend allows: CloudFront domain via CORS

2. **CloudFront to S3:** ✅
   - Files served via CDN
   - Caching enabled for performance

3. **SPA Routing:** ✅
   - 404 errors redirected to index.html
   - React Router works on all paths

---

## 🎯 Next Steps After Deployment

1. ✅ Test login functionality
2. ✅ Test API calls (profile, posts, etc.)
3. ✅ Check all pages load correctly
4. ✅ Test file uploads (images, profile pics)
5. ✅ Verify notifications work
6. ✅ Check performance (CloudFront caching)

---

**Last Updated:** January 22, 2026
**Status:** Ready for Production Deployment ✅
