param(
    [string]$SourceDir = (Join-Path $PSScriptRoot "Source"),
    [string]$OutputDir = (Join-Path $PSScriptRoot "Output"),
    [int]$Width = 1920,
    [int]$Height = 1920
)

Add-Type -AssemblyName System.Drawing

$extensions = @('.jpg', '.jpeg', '.png', '.bmp', '.gif', '.tif', '.tiff', '.webp')

if (-not (Test-Path -LiteralPath $SourceDir)) {
    Write-Host "Source folder not found: $SourceDir"
    exit 1
}

New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null

$files = Get-ChildItem -LiteralPath $SourceDir -File | Where-Object {
    $extensions -contains $_.Extension.ToLowerInvariant()
}

if (-not $files) {
    Write-Host "No supported image files found in: $SourceDir"
    exit 0
}

$success = 0
$failed = 0

foreach ($file in $files) {
    $outputPath = Join-Path $OutputDir $file.Name

    try {
        $sourceImage = [System.Drawing.Image]::FromFile($file.FullName)
        $resizedImage = New-Object System.Drawing.Bitmap($Width, $Height)
        $graphics = [System.Drawing.Graphics]::FromImage($resizedImage)

        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality

        $graphics.DrawImage($sourceImage, 0, 0, $Width, $Height)

        switch ($file.Extension.ToLowerInvariant()) {
            '.jpg' { $format = [System.Drawing.Imaging.ImageFormat]::Jpeg }
            '.jpeg' { $format = [System.Drawing.Imaging.ImageFormat]::Jpeg }
            '.png' { $format = [System.Drawing.Imaging.ImageFormat]::Png }
            '.bmp' { $format = [System.Drawing.Imaging.ImageFormat]::Bmp }
            '.gif' { $format = [System.Drawing.Imaging.ImageFormat]::Gif }
            '.tif' { $format = [System.Drawing.Imaging.ImageFormat]::Tiff }
            '.tiff' { $format = [System.Drawing.Imaging.ImageFormat]::Tiff }
            default { $format = [System.Drawing.Imaging.ImageFormat]::Png }
        }

        $resizedImage.Save($outputPath, $format)

        $success++
        Write-Host "Processed: $($file.Name)"
    }
    catch {
        $failed++
        Write-Host "Failed: $($file.Name) -> $($_.Exception.Message)"
    }
    finally {
        if ($graphics) { $graphics.Dispose() }
        if ($resizedImage) { $resizedImage.Dispose() }
        if ($sourceImage) { $sourceImage.Dispose() }
    }
}

Write-Host "Done. Success: $success, Failed: $failed"
Write-Host "Output folder: $OutputDir"
