# Image Resizer (1920x1920)

This project resizes all images from the `Source` folder to exactly `1920 x 1920` and saves them into `Output`.

## Folder Structure

- `Source/` - put original images here
- `Output/` - resized images are saved here
- `resize_images.ps1` - PowerShell version (no Python required)
- `resize_images.py` - Python version
- `requirment.txt` - Python dependency list

## Run with PowerShell (Recommended on your current setup)

From this folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\resize_images.ps1
```

## Run with Python

1. Install Python 3.
2. Install dependency:

```powershell
pip install -r .\requirment.txt
```

3. Run:

```powershell
python .\resize_images.py
```

## Notes

- Supported formats: `.jpg`, `.jpeg`, `.png`, `.bmp`, `.gif`, `.tif`, `.tiff`, `.webp`
- Output files keep the same filename as input files.
- `Output` folder is created automatically if it does not exist.
