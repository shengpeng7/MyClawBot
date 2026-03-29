Set-Location 'C:\Users\ZhuanZ1\.openclaw\.backup-temp'
Write-Host "=== Testing fetch with gh creds ==="
$env:GIT_TRACE = "1"
$fetchOut = git fetch origin main 2>&1
$exit = $LASTEXITCODE
Write-Host "exit: $exit"
Write-Host "output: $fetchOut"
