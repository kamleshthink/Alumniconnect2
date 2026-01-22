# ✅ COMPLETE DEPLOYMENT CHECKLIST - AlumniConnect AWS

**Date:** January 22, 2026  
**Project:** AlumniConnect  
**Infrastructure:** AWS (EC2 + S3 + CloudFront + MongoDB)  
**Status:** Ready for Deployment

---

## 📋 PRE-DEPLOYMENT SETUP

### Code Changes (✅ DONE)
- [x] Backend CORS updated with CloudFront domain
- [x] Frontend API URL changed to production backend
- [x] Environment files configured
- [x] Documentation created

### AWS Prerequisites
- [ ] AWS Account created and active
- [ ] Free Tier limits checked
- [ ] Billing alerts set up
- [ ] IAM user created with S3 + CloudFront access

### Local Development Setup
- [ ] Node.js installed (v16+)
- [ ] npm installed
- [ ] AWS CLI installed and configured (`aws configure`)
- [ ] Git configured (if using version control)

---

## 🔧 BACKEND SETUP (EC2)

### EC2 Instance Configuration
- [ ] EC2 instance created (t2.micro for free tier)
- [ ] OS: Amazon Linux 2 or Ubuntu
- [ ] SSH key pair created and saved securely
- [ ] Security Group configured:
  - [ ] Port 22 (SSH) - Your IP only
  - [ ] Port 443 (HTTPS) - All traffic
  - [ ] Port 80 (HTTP) - Redirect to HTTPS
  - [ ] Port 5000 (Backend API) - All traffic

### Domain Configuration
- [ ] Domain name: `alumniconnectbackend.acebits.in`
- [ ] DNS A record pointing to EC2 instance
- [ ] SSL Certificate installed (Let's Encrypt or AWS)
- [ ] HTTPS working (https://alumniconnectbackend.acebits.in)

### Backend Code Deployment
- [ ] SSH into EC2: `ssh -i key.pem ec2-user@alumniconnectbackend.acebits.in`
- [ ] Clone/upload backend code
- [ ] Copy `.env.production` file with all secrets
- [ ] Run: `npm install`
- [ ] Run: `npm start` or setup PM2

### PM2 Setup (Process Management)
- [ ] PM2 installed: `npm install -g pm2`
- [ ] Backend started: `pm2 start src/server.js --name "alumni-connect"`
- [ ] PM2 startup enabled: `pm2 startup`
- [ ] Configuration saved: `pm2 save`
- [ ] Verify: `pm2 status` shows app running

### Environment Variables (Backend)
- [ ] `PORT=5000`
- [ ] `NODE_ENV=production`
- [ ] `MONGODB_URI=your_mongodb_uri`
- [ ] `CORS_ORIGIN=https://d2uf0m4eyl0kyk.cloudfront.net,https://alumniconnect.acebits.in`
- [ ] `FRONTEND_URL=https://d2uf0m4eyl0kyk.cloudfront.net`
- [ ] `JWT_SECRET=your_secret_key`
- [ ] `FIREBASE_*` credentials
- [ ] `CLOUDINARY_*` credentials
- [ ] Other API keys configured

### Backend Testing
- [ ] Health check works: `curl https://alumniconnectbackend.acebits.in/api/health`
- [ ] Logs clean: `pm2 logs alumni-connect`
- [ ] No errors in PM2 logs
- [ ] Database connection verified
- [ ] All endpoints accessible

---

## 🌐 FRONTEND BUILD & S3 SETUP

### S3 Bucket Configuration
- [ ] S3 bucket created: `your-alumni-connect-bucket`
- [ ] Region selected (closest to users)
- [ ] Versioning enabled (optional)
- [ ] Static website hosting enabled
- [ ] Index document: `index.html`
- [ ] Error document: `index.html` (for SPA routing)
- [ ] Block Public Access: Disabled (need public access)
- [ ] Bucket policy configured for public read access

### S3 Bucket Policy
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::your-bucket/*"
    }
  ]
}
```
- [ ] Policy added to bucket

### Frontend Build
- [ ] Navigate to frontend directory
- [ ] Run: `npm install`
- [ ] Check `.env.production` is correct
- [ ] Run: `npm run build`
- [ ] Verify `dist/` folder created
- [ ] Check `dist/index.html` exists
- [ ] Check `dist/assets/` folder exists
- [ ] Build size reasonable (< 5MB typically)

### Frontend Files Upload
- [ ] AWS credentials configured: `aws configure`
- [ ] Test S3 access: `aws s3 ls`
- [ ] Upload: `aws s3 sync dist/ s3://your-bucket/ --delete`
- [ ] Verify upload: `aws s3 ls s3://your-bucket/ --recursive`
- [ ] All files present in S3

### S3 Optimization (Optional)
- [ ] CORS configuration set
- [ ] Cache headers configured
- [ ] Compression enabled
- [ ] Encryption enabled

---

## 🚀 CLOUDFRONT DISTRIBUTION SETUP

### Distribution Configuration
- [ ] CloudFront distribution created
- [ ] Origin: S3 bucket
- [ ] Origin Access Identity (OAI): Configured
- [ ] Domain name: `d2uf0m4eyl0kyk.cloudfront.net`
- [ ] Default root object: `index.html`
- [ ] Compress objects automatically: Enabled
- [ ] Cache policy: Standard caching
- [ ] Viewer protocol policy: Redirect HTTP to HTTPS

### Error Responses Configuration
- [ ] 403 Forbidden → `/index.html` (Status 200)
- [ ] 404 Not Found → `/index.html` (Status 200)
- [ ] This enables SPA routing

### SSL/TLS Configuration
- [ ] SSL/TLS certificate: AWS Certificate Manager
- [ ] Certificate domain: `d2uf0m4eyl0kyk.cloudfront.net`
- [ ] Security policy: Latest TLS version
- [ ] Certificate status: Issued ✅

### Custom Domain (Optional)
- [ ] If using custom domain: `alumniconnect.acebits.in`
- [ ] CNAME record added: Points to CloudFront domain
- [ ] Certificate issued for custom domain
- [ ] HTTPS working on custom domain

### Initial Deployment
- [ ] Distribution created
- [ ] Distribution status: Deployed (may take 5-10 minutes)
- [ ] Test CloudFront URL: `https://d2uf0m4eyl0kyk.cloudfront.net`
- [ ] Page loads successfully
- [ ] Assets load (JS, CSS, images)

---

## 🔄 CACHE & INVALIDATION

### Initial CloudFront Invalidation
- [ ] Create invalidation: `aws cloudfront create-invalidation --distribution-id YOUR_ID --paths "/*"`
- [ ] Wait for completion (usually 1-5 minutes)
- [ ] Verify: `aws cloudfront get-invalidation --distribution-id YOUR_ID --id INVALIDATION_ID`

### Cache Configuration
- [ ] HTML files: No cache (must-revalidate)
- [ ] JS/CSS files: Long cache (1 year with versioning)
- [ ] Images: Medium cache (30 days)
- [ ] CloudFront cache cleared before testing

---

## 🧪 TESTING & VERIFICATION

### Frontend Testing
- [ ] [ ] Frontend URL accessible: `https://d2uf0m4eyl0kyk.cloudfront.net`
- [ ] [ ] Page loads without 404 errors
- [ ] [ ] No CSS/JS loading errors
- [ ] [ ] Page layout looks correct
- [ ] [ ] Images display properly
- [ ] [ ] Responsive design works (mobile/tablet/desktop)
- [ ] [ ] Service Worker loads
- [ ] [ ] PWA manifest loads

### Backend Connectivity Testing
- [ ] [ ] Backend health check: `curl https://alumniconnectbackend.acebits.in/api/health`
- [ ] [ ] CORS headers present in response
- [ ] [ ] Response time acceptable (< 1 second)
- [ ] [ ] Database query working
- [ ] [ ] Error handling working

### API Integration Testing
- [ ] [ ] Open browser DevTools → Network tab
- [ ] [ ] Open browser Console
- [ ] [ ] Check for CORS errors
- [ ] [ ] Click login button
- [ ] [ ] Verify API call to backend
- [ ] [ ] Verify response received
- [ ] [ ] Check response data in console
- [ ] [ ] No 403/401 errors
- [ ] [ ] No "Access-Control-Allow-Origin" errors

### Functional Testing
- [ ] [ ] User login works
- [ ] [ ] User registration works
- [ ] [ ] View profile works
- [ ] [ ] Create/edit posts works
- [ ] [ ] View other users works
- [ ] [ ] Search works
- [ ] [ ] Notifications work (if implemented)
- [ ] [ ] File upload works
- [ ] [ ] Messages/chat works (if implemented)
- [ ] [ ] All main features working

### Browser Console Check
- [ ] [ ] No critical errors
- [ ] [ ] No CORS errors
- [ ] [ ] No 404 errors for assets
- [ ] [ ] No security warnings
- [ ] [ ] API calls show successful status codes (200, 201)

### Performance Testing
- [ ] [ ] Page load time < 3 seconds
- [ ] [ ] First paint < 1 second
- [ ] [ ] Largest contentful paint < 2 seconds
- [ ] [ ] No layout shifts (CLS < 0.1)

---

## 📊 MONITORING & LOGS

### Backend Logs
- [ ] [ ] Check PM2 logs: `pm2 logs alumni-connect`
- [ ] [ ] No error messages
- [ ] [ ] Connection successful messages shown
- [ ] [ ] Database queries executing
- [ ] [ ] Request logs showing frontend access

### CloudWatch Metrics (Optional but Recommended)
- [ ] [ ] EC2 CPU usage normal (< 20%)
- [ ] [ ] EC2 Memory usage normal
- [ ] [ ] Network traffic as expected
- [ ] [ ] No error rates
- [ ] [ ] Request count matches testing

### AWS Billing
- [ ] [ ] No unexpected charges
- [ ] [ ] Within free tier limits
- [ ] [ ] Billing alerts configured
- [ ] [ ] Usage dashboard reviewed

---

## 🔐 SECURITY VERIFICATION

### HTTPS/SSL
- [ ] [ ] Frontend HTTPS working: Green lock icon
- [ ] [ ] Backend HTTPS working: Green lock icon
- [ ] [ ] Certificates valid (not expired)
- [ ] [ ] No mixed content warnings

### CORS Security
- [ ] [ ] Only specific origins allowed
- [ ] [ ] CloudFront domain in allowlist
- [ ] [ ] Localhost allowed for development
- [ ] [ ] No wildcard origin allowed (except dev)

### Environment Security
- [ ] [ ] .env file not in git repository
- [ ] [ ] Secrets not exposed in logs
- [ ] [ ] Credentials stored only on EC2
- [ ] [ ] AWS credentials not in code

### Database Security
- [ ] [ ] MongoDB password protected
- [ ] [ ] IP whitelist configured (if applicable)
- [ ] [ ] Backups enabled (if applicable)
- [ ] [ ] Encryption at rest enabled (if applicable)

---

## 📝 DOCUMENTATION & MAINTENANCE

### Documentation
- [ ] [ ] README.md updated with deployment info
- [ ] [ ] Environment variables documented
- [ ] [ ] Deployment steps documented
- [ ] [ ] Troubleshooting guide created
- [ ] [ ] Architecture diagram available

### Backups & Recovery
- [ ] [ ] Database backup strategy planned
- [ ] [ ] Code version control setup (git)
- [ ] [ ] Deployment scripts version controlled
- [ ] [ ] .env backups (safely stored, not in git)

### Monitoring Setup
- [ ] [ ] Error alerts configured
- [ ] [ ] Performance alerts configured
- [ ] [ ] Uptime monitoring configured
- [ ] [ ] Log aggregation setup (optional)

### Maintenance Plan
- [ ] [ ] Regular backup schedule defined
- [ ] [ ] Updates/patches plan defined
- [ ] [ ] Scaling plan if traffic increases
- [ ] [ ] Cost optimization strategy

---

## 🚀 GO-LIVE CHECKLIST

### Final Verification
- [ ] [ ] All tests passed
- [ ] [ ] No critical issues
- [ ] [ ] Performance acceptable
- [ ] [ ] Security verified
- [ ] [ ] Backups created
- [ ] [ ] Monitoring active

### Communication
- [ ] [ ] Team notified of deployment
- [ ] [ ] Users informed (if applicable)
- [ ] [ ] Support team briefed
- [ ] [ ] Escalation plan ready

### Post-Deployment
- [ ] [ ] Monitor first 24 hours closely
- [ ] [ ] Check error rates regularly
- [ ] [ ] Verify all features working
- [ ] [ ] User feedback collected
- [ ] [ ] Issues logged and prioritized

---

## 📞 TROUBLESHOOTING REFERENCE

| Issue | Solution |
|-------|----------|
| CORS Error | Check backend CORS origins, restart backend |
| 404 on refresh | Verify CloudFront error responses configured |
| Old content showing | Create CloudFront invalidation, clear cache |
| Backend not responding | Check EC2 running, PM2 status, security groups |
| Images not loading | Check S3 permissions, S3 object ACL |
| Build fails | Delete node_modules, clear npm cache, reinstall |
| SSL certificate error | Verify certificate domain matches |
| Database connection error | Check MongoDB connection string, IP whitelist |

---

## 🎉 DEPLOYMENT COMPLETE

Once all checkboxes are marked ✅:

1. **Infrastructure is live**
2. **Frontend accessible globally via CloudFront**
3. **Backend running securely on EC2**
4. **Frontend and Backend connected**
5. **All features tested and working**
6. **Monitoring in place**
7. **Backups configured**

**Status:** ✅ **PRODUCTION READY**

---

## 📞 Support Resources

- AWS Documentation: https://docs.aws.amazon.com/
- AWS Free Tier: https://aws.amazon.com/free/
- Node.js PM2: https://pm2.keymetrics.io/
- MongoDB: https://docs.mongodb.com/
- Express.js: https://expressjs.com/

---

**Deployment Date:** January 22, 2026  
**Last Updated:** January 22, 2026  
**Project Status:** ✅ Ready for Launch

---

### Quick Reference Commands

```bash
# Backend
ssh -i key.pem ec2-user@alumniconnectbackend.acebits.in
pm2 status
pm2 logs alumni-connect
pm2 restart alumni-connect

# Frontend Build & Deploy
cd frontend
npm install
npm run build
cd ..
aws s3 sync frontend/dist/ s3://bucket/ --delete
aws cloudfront create-invalidation --distribution-id ID --paths "/*"

# Verification
curl https://alumniconnectbackend.acebits.in/api/health
open https://d2uf0m4eyl0kyk.cloudfront.net
```

---

**All set! Your AlumniConnect application is ready to go live! 🚀**
