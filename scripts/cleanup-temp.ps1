if (Test-Path 'C:\Users\ZhuanZ1\.openclaw\.backup-temp') {
    Write-Host "Directory exists, trying to clean..."
    Get-ChildItem 'C:\Users\ZhuanZ1\.openclaw\.backup-temp' -ErrorAction SilentlyContinue | Select-Object Name
    $err = $null
    Remove-Item 'C:\Users\ZhuanZ1\.openclaw\.backup-temp' -Recurse -Force -ErrorVariable err
    if ($err) {
        Write-Host "Error removing: $err"
        # Try with takeown
        & takeown /f 'C:\Users\ZhuanZ1\.openclaw\.backup-temp' /r /d y 2>&1 | Out-Null
        Start-Sleep 2
        Remove-Item 'C:\Users\ZhuanZ1\.openclaw\.backup-temp' -Recurse -Force -ErrorAction SilentlyContinue
    }
    if (Test-Path 'C:\Users\ZhuanZ1\.openclaw\.backup-temp') {
        Write-Host "Still exists!"
    } else {
        Write-Host "Cleaned!"
    }
} else {
    Write-Host "Directory does not exist"
}
