Set-Location 'C:\Users\ZhuanZ1\.openclaw\.backup-temp'
Write-Host "=== Credential helper ==="
git config --get credential.helper

Write-Host ""
Write-Host "=== Current branch ==="
git branch

Write-Host ""
Write-Host "=== git push -u origin main --force ==="
$pushOut = git push -u origin main --force 2>&1
$pushExit = $LASTEXITCODE
Write-Host "exit: $pushExit"
Write-Host $pushOut

Write-Host ""
Write-Host "=== ls-remote after push ==="
$ls = git ls-remote origin main 2>&1
Write-Host "exit: $LASTEXITCODE"
Write-Host $ls
