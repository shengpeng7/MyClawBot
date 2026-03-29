Set-Location 'C:\Users\ZhuanZ1\.openclaw\.backup-temp'
Write-Host "=== Testing git ls-remote (uses gh creds) ==="
$lsOut = git ls-remote origin main 2>&1
Write-Host "ls-remote exit: $LASTEXITCODE"
Write-Host $lsOut

Write-Host ""
Write-Host "=== Testing git push -u origin main --force ==="
$pushOut = git push -u origin main --force 2>&1
Write-Host "push exit: $LASTEXITCODE"
Write-Host $pushOut

Write-Host ""
Write-Host "=== After push, ls-remote ==="
$lsOut2 = git ls-remote origin main 2>&1
Write-Host "ls-remote exit: $LASTEXITCODE"
Write-Host $lsOut2
