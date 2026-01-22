# AWS Deployment Script - AlumniConnect Frontend (Windows PowerShell)
# This script builds the frontend and uploads to AWS S3 + CloudFront invalidation

param(
    [string]$BucketName = "your-s3-bucket-name",  # ⚠️ CHANGE THIS
    [string]$CloudFrontDistId = "your-distribution-id"  # ⚠️ CHANGE THIS
)

$ErrorActionPreference = "Stop"

# Configuration
$FrontendDir = "frontend"
$BuildOutputDir = "$FrontendDir\dist"

Write-Host "🚀 Starting AWS Deployment Process..." -ForegroundColor Cyan
Write-Host ""

Write-Host "📋 Deployment Configuration:" -ForegroundColor Yellow
Write-Host "   Frontend Directory: $FrontendDir"
Write-Host "   Build Output: $BuildOutputDir"
Write-Host "   S3 Bucket: $BucketName"
Write-Host "   CloudFront ID: $CloudFrontDistId"
Write-Host ""

try {
    # Step 1: Install dependencies
    Write-Host "📦 Step 1: Installing dependencies..." -ForegroundColor Yellow
    Push-Location $FrontendDir
    npm install
    if ($LASTEXITCODE -ne 0) {
        throw "npm install failed"
    }
    Pop-Location
    Write-Host "✅ Dependencies installed" -ForegroundColor Green

    # Step 2: Build frontend
    Write-Host "🔨 Step 2: Building frontend..." -ForegroundColor Yellow
    Push-Location $FrontendDir
    npm run build
    if ($LASTEXITCODE -ne 0) {
        throw "Build failed"
    }
    Pop-Location
    Write-Host "✅ Build successful" -ForegroundColor Green

    # Step 3: Check build output
    if (-not (Test-Path $BuildOutputDir)) {
        throw "Build output directory not found: $BuildOutputDir"
    }

    $BuildSize = "{0:N0} MB" -f ((Get-ChildItem -Path $BuildOutputDir -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB)
    $FileCount = (Get-ChildItem -Path $BuildOutputDir -Recurse -File | Measure-Object).Count
    Write-Host "   Build Size: $BuildSize" -ForegroundColor Green
    Write-Host "   Files: $FileCount" -ForegroundColor Green

    # Step 4: Upload to S3
    Write-Host "☁️  Step 3: Uploading to AWS S3..." -ForegroundColor Yellow
    $DeploymentDate = Get-Date -Format "yyyy-MM-dd_HH:mm:ss"
    
    aws s3 sync $BuildOutputDir "s3://$BucketName/" `
        --delete `
        --exclude "*.map" `
        --cache-control "public, max-age=31536000" `
        --metadata "deployment-date=$DeploymentDate"

    if ($LASTEXITCODE -ne 0) {
        throw "S3 upload failed"
    }
    Write-Host "✅ S3 upload successful" -ForegroundColor Green

    # Step 5: CloudFront invalidation
    Write-Host "🔄 Step 4: Creating CloudFront invalidation..." -ForegroundColor Yellow
    $InvalidationId = aws cloudfront create-invalidation `
        --distribution-id $CloudFrontDistId `
        --paths "/*" `
        --query 'Invalidation.Id' `
        --output text

    if ($LASTEXITCODE -ne 0) {
        throw "CloudFront invalidation failed"
    }
    Write-Host "✅ CloudFront invalidation created" -ForegroundColor Green
    Write-Host "   Invalidation ID: $InvalidationId"

    # Step 6: Wait for invalidation
    Write-Host "⏳ Step 5: Waiting for CloudFront invalidation to complete..." -ForegroundColor Yellow
    aws cloudfront wait invalidation-completed `
        --distribution-id $CloudFrontDistId `
        --id $InvalidationId

    if ($LASTEXITCODE -ne 0) {
        throw "Failed to complete invalidation"
    }
    Write-Host "✅ CloudFront cache cleared" -ForegroundColor Green

    # Success message
    Write-Host ""
    Write-Host "🎉 Deployment Complete!" -ForegroundColor Green
    Write-Host ""
    Write-Host "📊 Summary:" -ForegroundColor Cyan
    Write-Host "   ✅ Frontend built successfully"
    Write-Host "   ✅ Uploaded to S3: s3://$BucketName/"
    Write-Host "   ✅ CloudFront invalidation: $InvalidationId"
    Write-Host ""
    Write-Host "🌐 Your app is live at:" -ForegroundColor Cyan
    Write-Host "   https://d2uf0m4eyl0kyk.cloudfront.net"
    Write-Host ""
    Write-Host "💡 Tip: Changes should be visible within 1-5 minutes" -ForegroundColor Yellow
    Write-Host ""

} catch {
    Write-Host "❌ Error: $_" -ForegroundColor Red
    exit 1
}
