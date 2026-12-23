Add-Type -AssemblyName System.Drawing
$src = "D:\ANSH SINGH\VIBE CODING\LUNARA\LUNARA_UI\assets\logo\logo-variations\lunara-app-icon.png"
$resRoot = "D:\ANSH SINGH\VIBE CODING\LUNARA\android\app\src\main\res"
$sizes = @{ "mipmap-mdpi" = 48; "mipmap-hdpi" = 72; "mipmap-xhdpi" = 96; "mipmap-xxhdpi" = 144; "mipmap-xxxhdpi" = 192 }
$img = [System.Drawing.Image]::FromFile($src)
foreach ($folder in $sizes.Keys) {
    $dir = Join-Path $resRoot $folder
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
    $size = $sizes[$folder]
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.DrawImage($img, 0, 0, $size, $size)
    $bmp.Save((Join-Path $dir "ic_launcher.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose()
    Write-Output "icon $folder $size"
}
$img.Dispose()
