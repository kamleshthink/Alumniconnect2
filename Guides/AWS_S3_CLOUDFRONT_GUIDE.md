# AWS S3 & CloudFront - Files & Structure Guide

## 📁 What is `dist/` Folder?

The `dist` (distribution) folder is created after running `npm run build`. It contains:
- **Optimized HTML** - Minified and optimized
- **Bundled JavaScript** - All JS code merged into fewer files
- **CSS files** - Styles bundled and minified
- **Assets** - Images, fonts, etc.
- **Source maps** - For debugging (optional, can exclude)

---

## 📂 Typical `dist/` Folder Structure

```
dist/
├── index.html                    ← Main entry point
├── favicon.ico
├── manifest.json                 ← PWA manifest
├── robots.txt                    ← SEO
├── sitemap.xml                   ← SEO
├── service-worker.js             ← PWA service worker
├── assets/
│   ├── js/
│   │   ├── main.xxxxx.js         ← Main app bundle
│   │   ├── vendor.xxxxx.js       ← Dependencies
│   │   └── ...other chunks
│   ├── css/
│   │   ├── style.xxxxx.css       ← Bundled styles
│   │   └── ...other styles
│   └── images/
│       ├── logo.png
│       ├── hero.jpg
│       └── ...other images
└── _redirects                    ← URL redirects (for Netlify/Vercel)
```

---

## 🚀 AWS S3 Upload Structure

After uploading `dist/` to S3, your bucket should look like:

```
s3://your-alumni-connect-bucket/
├── index.html
├── favicon.ico
├── manifest.json
├── robots.txt
├── sitemap.xml
├── service-worker.js
└── assets/
    ├── js/
    ├── css/
    └── images/
```

---

## 📊 File Size Expectations

Typical production build sizes:
- **HTML:** 10-50 KB
- **JS bundles:** 100-500 KB (gzipped)
- **CSS:** 20-100 KB (gzipped)
- **Images:** Varies (should be optimized)
- **Total:** Usually 300 KB - 2 MB

---

## 🔧 CloudFront Configuration

### Origin Settings
```
Origin Name: MyBucket
Origin Type: S3
Domain Name: your-bucket.s3.amazonaws.com
S3 Access: Origin access identity (OAI)
```

### Behaviors
```
Path Pattern: /*
Origin: MyBucket
Viewer Protocol Policy: Redirect HTTP to HTTPS
Cache Policy: CachingOptimized
```

### Error Responses
```
404 Not Found → /index.html (for SPA routing)
403 Forbidden → /index.html (for SPA routing)
```

---

## ⚡ Cache Settings for Different File Types

### Set in CloudFront or S3 metadata:

```
HTML files (index.html):
  Cache-Control: public, max-age=0, must-revalidate
  (Always fetch fresh)

JS/CSS files (with hash in name):
  Cache-Control: public, max-age=31536000
  (Cache for 1 year since filename changes on update)

Images, fonts:
  Cache-Control: public, max-age=2592000
  (Cache for 30 days)
```

---

## 📤 Upload Methods

### Method 1: AWS CLI (Recommended)
```bash
# Full sync
aws s3 sync dist/ s3://your-bucket/ --delete

# Exclude source maps
aws s3 sync dist/ s3://your-bucket/ --delete --exclude "*.map"

# With cache settings
aws s3 sync dist/ s3://your-bucket/ --delete \
  --exclude "*.map" \
  --cache-control "public, max-age=31536000"
```

### Method 2: AWS Console
1. S3 → Your bucket → Upload
2. Drag & drop entire `dist/` contents
3. Make sure index.html is at root level

### Method 3: AWS S3 Sync Script
See: `deploy-aws.ps1` or `deploy-aws.sh`

---

## 🔄 Update Process

Every time you make changes:

```
1. npm run build          → Creates new dist/
2. aws s3 sync           → Uploads to S3
3. CloudFront invalidate → Clears cache
```

Changes visible within **1-5 minutes** typically.

---

## ⚠️ Common Mistakes to Avoid

❌ **Don't:**
- Upload entire project to S3 (only `dist/` contents)
- Forget to invalidate CloudFront cache
- Set index.html to cache forever
- Upload with wrong permissions (not public)
- Use relative paths in index.html (use root-relative)

✅ **Do:**
- Only upload `dist/` folder contents
- Invalidate CloudFront after every deployment
- Use versioned filenames for JS/CSS
- Make S3 objects public
- Use absolute paths starting with `/`

---

## 🔍 Verify Upload Success

```bash
# List S3 bucket contents
aws s3 ls s3://your-bucket/ --recursive

# Check specific file
aws s3 ls s3://your-bucket/index.html

# Get file metadata
aws s3api head-object --bucket your-bucket --key index.html
```

---

## 🌐 Access Your App After Upload

```
Via CloudFront:
https://d2uf0m4eyl0kyk.cloudfront.net

Via Custom Domain (if configured):
https://alumniconnect.acebits.in
```

---

## 📝 Deployment Checklist

- [ ] `npm run build` completed successfully
- [ ] `dist/` folder created and contains files
- [ ] index.html exists at root of dist/
- [ ] All asset paths in HTML are correct
- [ ] AWS credentials configured
- [ ] S3 bucket is public
- [ ] AWS CLI can access bucket: `aws s3 ls`
- [ ] Run upload: `aws s3 sync dist/ s3://bucket/ --delete`
- [ ] Create CloudFront invalidation
- [ ] Test at CloudFront URL
- [ ] Verify all pages load
- [ ] Check console for API errors

---

## 🚨 Troubleshooting Upload Issues

### Issue: `Access Denied` when uploading
```
Solution:
1. Check AWS credentials: aws sts get-caller-identity
2. Verify bucket exists: aws s3 ls
3. Check IAM permissions for bucket
```

### Issue: Files uploaded but don't appear
```
Solution:
1. Clear CloudFront cache
2. Hard refresh browser (Ctrl+Shift+R)
3. Check CloudFront distribution is active
```

### Issue: HTML loads but CSS/JS don't work
```
Solution:
1. Check S3 permissions (objects must be public)
2. Verify file paths in HTML (should be /assets/...)
3. Check CloudFront behaviors configuration
```

### Issue: 404 on page refresh
```
Solution:
1. CloudFront Error Responses:
   404 → /index.html
   403 → /index.html
2. This enables SPA routing
```

---

## 📊 Monitoring & Performance

### Check CloudFront Performance
```bash
aws cloudfront get-distribution-statistics \
  --distribution-id YOUR_ID
```

### View Invalidation Status
```bash
aws cloudfront list-invalidations \
  --distribution-id YOUR_ID
```

### Check S3 Metrics
AWS Console → CloudWatch → S3 Metrics

---

## 🎯 File Upload Best Practices

1. **Minimize Size:**
   - Gzip compression enabled
   - Minified JS/CSS
   - Optimized images

2. **Organize Structure:**
   - Assets in `/assets/`
   - Keep public files at root
   - Consistent naming

3. **Cache Optimization:**
   - HTML: No cache
   - JS/CSS with hash: Long cache
   - Images: Medium cache

4. **Security:**
   - Make objects public
   - Use HTTPS only
   - Implement CORS if needed

---

## 🔐 S3 Bucket Policy for Public Access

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

---

**Created:** January 22, 2026
**AWS Free Tier Friendly:** Yes ✅
