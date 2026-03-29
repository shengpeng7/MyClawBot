Set-Location 'C:\Users\ZhuanZ1\.openclaw\.backup-temp'
Write-Host "=== Before fetch ==="
Write-Host "HEAD: $(git rev-parse HEAD 2>$null)"
Write-Host "origin/main: $(git rev-parse origin/main 2>$null)"
Write-Host "git ls-remote origin: $(git ls-remote origin 2>$null)"

Write-Host "`n=== git fetch origin main ==="
git fetch origin main 2>&1

Write-Host "`n=== After fetch ==="
Write-Host "origin/main: $(git rev-parse origin/main 2>$null)"
Write-Host "HEAD: $(git rev-parse HEAD 2>$null)"
