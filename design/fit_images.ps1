# Center-crops every picture in images\<bird>\ to 2:3 and saves it as puzzle.jpg (1200x1800).
Add-Type -AssemblyName System.Drawing
$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
$opts = New-Object System.Drawing.Imaging.EncoderParameters 1
$opts.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), 92L

foreach ($dir in Get-ChildItem (Join-Path $PSScriptRoot 'images') -Directory) {
    $src = Get-ChildItem $dir.FullName -File |
        Where-Object { $_.Extension -in '.png', '.jpg', '.jpeg' -and $_.Name -ne 'puzzle.jpg' } |
        Sort-Object LastWriteTime | Select-Object -Last 1
    if (-not $src) { continue }

    $img = [System.Drawing.Image]::FromFile($src.FullName)
    $w = [Math]::Min($img.Width, [int][Math]::Floor($img.Height * 2 / 3))
    $h = [Math]::Min($img.Height, [int][Math]::Floor($img.Width * 3 / 2))
    $crop = New-Object System.Drawing.Rectangle ([int](($img.Width - $w) / 2)), ([int](($img.Height - $h) / 2)), $w, $h

    $out = New-Object System.Drawing.Bitmap 1200, 1800
    $g = [System.Drawing.Graphics]::FromImage($out)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.PixelOffsetMode = 'HighQuality'
    $g.DrawImage($img, (New-Object System.Drawing.Rectangle 0, 0, 1200, 1800), $crop, [System.Drawing.GraphicsUnit]::Pixel)
    $out.Save((Join-Path $dir.FullName 'puzzle.jpg'), $codec, $opts)

    $note = if ($w -lt 1200) { " (upscaled from ${w}x${h}, may look soft)" } else { '' }
    "$($dir.Name): $($src.Name) -> puzzle.jpg$note"
    $g.Dispose(); $out.Dispose(); $img.Dispose()
}
