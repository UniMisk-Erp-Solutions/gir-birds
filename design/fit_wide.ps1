# Center-crops the newest png/jpg in landscape\<bird>\ to 16:9 and saves landscape\ready\<bird>.jpg (1920x1080).
Add-Type -AssemblyName System.Drawing
$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
$opts = New-Object System.Drawing.Imaging.EncoderParameters 1
$opts.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), 92L
$root = Join-Path $PSScriptRoot 'landscape'
$ready = Join-Path $root 'ready'
New-Item -ItemType Directory -Force $ready | Out-Null

foreach ($dir in Get-ChildItem $root -Directory | Where-Object Name -ne 'ready') {
    $src = Get-ChildItem $dir.FullName -File | Where-Object { $_.Extension -in '.png', '.jpg', '.jpeg' } |
        Sort-Object LastWriteTime | Select-Object -Last 1
    if (-not $src) { continue }
    $img = [System.Drawing.Image]::FromFile($src.FullName)
    $w = [Math]::Min($img.Width, [int][Math]::Floor($img.Height * 16 / 9))
    $h = [Math]::Min($img.Height, [int][Math]::Floor($img.Width * 9 / 16))
    $crop = New-Object System.Drawing.Rectangle ([int](($img.Width - $w) / 2)), ([int](($img.Height - $h) / 2)), $w, $h
    $out = New-Object System.Drawing.Bitmap 1920, 1080
    $g = [System.Drawing.Graphics]::FromImage($out)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.PixelOffsetMode = 'HighQuality'
    $g.DrawImage($img, (New-Object System.Drawing.Rectangle 0, 0, 1920, 1080), $crop, [System.Drawing.GraphicsUnit]::Pixel)
    $out.Save((Join-Path $ready "$($dir.Name).jpg"), $codec, $opts)
    $note = if ($w -lt 1920) { " (upscaled from ${w}x${h}, may look soft)" } else { '' }
    "$($dir.Name) -> ready\$($dir.Name).jpg$note"
    $g.Dispose(); $out.Dispose(); $img.Dispose()
}
