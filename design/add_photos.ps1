# Puts the pictures from "Desktop\Gir birds photo" into the app.
# Wide: centre crop to 16:9, 1920x1080. Portrait (new birds only): the whole picture over a dimmed, zoomed copy.
Add-Type -AssemblyName System.Drawing, PresentationCore
$src = "$env:USERPROFILE\Desktop\Gir birds photo"
$app = Join-Path $PSScriptRoot '..\assets\puzzles'
$jpeg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
$q = New-Object System.Drawing.Imaging.EncoderParameters 1
$q.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), ([long]88)

function Read-Picture($path) {   # WPF also reads WebP files that are named .png
    $in = [IO.File]::OpenRead($path)
    $frame = [System.Windows.Media.Imaging.BitmapDecoder]::Create($in, 'None', 'OnLoad').Frames[0]
    $enc = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($frame))
    $ms = New-Object IO.MemoryStream; $enc.Save($ms); $in.Dispose()
    [System.Drawing.Image]::FromStream($ms)
}
function Get-Cover($img, $aspect) {
    $w = $img.Width; $h = [int]($w / $aspect)
    if ($h -gt $img.Height) { $h = $img.Height; $w = [int]($h * $aspect) }
    New-Object System.Drawing.Rectangle ([int](($img.Width - $w) / 2)), ([int](($img.Height - $h) / 2)), $w, $h
}
function Save-Picture($img, $path, $w, $h, [switch]$whole) {
    $bmp = New-Object System.Drawing.Bitmap $w, $h
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
    $full = New-Object System.Drawing.Rectangle 0, 0, $w, $h
    $g.DrawImage($img, $full, (Get-Cover $img ($w / $h)), 'Pixel')
    if ($whole) {
        $g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(90, 0, 0, 0))), $full)
        $ph = [int]($img.Height * $w / $img.Width)
        $g.DrawImage($img, 0, [int](($h - $ph) / 2), $w, $ph)
    }
    $bmp.Save($path, $jpeg, $q); $g.Dispose(); $bmp.Dispose()
}

foreach ($line in Get-Content (Join-Path $PSScriptRoot 'add_photos.txt') -Encoding UTF8) {
    $id, $new, $file = $line.Split('|')
    $file = [Environment]::ExpandEnvironmentVariables($file)
    $path = if ([IO.Path]::IsPathRooted($file)) { $file } else { Join-Path $src $file }
    $img = Read-Picture $path
    Save-Picture $img (Join-Path $app "birds_wide\$id.jpg") 1920 1080
    if ($new -eq '1') { Save-Picture $img (Join-Path $app "birds\$id.jpg") 1024 1536 -whole }
    "$id  $($img.Width)x$($img.Height)"
    $img.Dispose()
}
