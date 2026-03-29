Set-Location 'C:\Users\ZhuanZ1\.openclaw\.backup-temp'
Write-Host "origin/main before: $(git rev-parse origin/main 2>`$null)"
Write-Host "HEAD: $(git rev-parse HEAD)"
Write-Host "---"
Write-Host "git fetch origin main..."
$fetchOut = git fetch origin main 2>&1
Write-Host "exit: $LASTEXITCODE"
Write-Host "output: $fetchOut"
Write-Host "---"
Write-Host "origin/main after: $(git rev-parse origin/main 2>`$null)"
Write-Host "HEAD: $(git rev-parse HEAD)"
