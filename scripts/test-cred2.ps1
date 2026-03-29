Set-Location 'C:\Users\ZhuanZ1\.openclaw\.backup-temp'
Write-Host "=== Git credential helper ==="
git config --get credential.helper
Write-Host ""

Write-Host "=== Testing ls-remote (read - should work) ==="
$ls = git ls-remote origin main 2>&1
Write-Host "exit: $LASTEXITCODE"
Write-Host $ls

Write-Host ""
Write-Host "=== ls-remote without 2>&1 ==="
$ls2 = git ls-remote origin main
Write-Host "exit: $LASTEXITCODE"
Write-Host $ls2

Write-Host ""
Write-Host "=== Trying push dry-run ==="
$dry = git push -u origin main --force --dry-run 2>&1
Write-Host "exit: $LASTEXITCODE"
Write-Host $dry
