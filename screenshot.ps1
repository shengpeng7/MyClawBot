Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$screen = [System.Windows.Forms.Screen]::PrimaryScreen
$bounds = $screen.Bounds

$screenshot = New-Object System.Drawing.Bitmap $bounds.Width, $bounds.Height
$graphics = [System.Drawing.Graphics]::FromImage($screenshot)

$graphics.CopyFromScreen($bounds.Location, [System.Drawing.Point]::Empty, $bounds.Size)

$screenshot.Save("C:\Users\ZhuanZ1\.openclaw\workspace\desktop-screenshot.png")

$graphics.Dispose()
$screenshot.Dispose()

Write-Host "Screenshot saved to desktop-screenshot.png"
