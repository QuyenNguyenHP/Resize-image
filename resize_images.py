from pathlib import Path
from PIL import Image, UnidentifiedImageError

TARGET_SIZE = (1920, 1920)

BASE_DIR = Path(__file__).resolve().parent
SOURCE_DIR = BASE_DIR / "Source"
OUTPUT_DIR = BASE_DIR / "Output"
SUPPORTED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".bmp", ".webp", ".tif", ".tiff"}


def resize_image(source_path: Path, output_path: Path) -> None:
    with Image.open(source_path) as image:
        resized = image.resize(TARGET_SIZE, Image.Resampling.LANCZOS)

        if output_path.suffix.lower() in {".jpg", ".jpeg"} and resized.mode in {"RGBA", "LA", "P"}:
            resized = resized.convert("RGB")

        output_path.parent.mkdir(parents=True, exist_ok=True)
        resized.save(output_path)


def main() -> None:
    if not SOURCE_DIR.exists():
        print(f"Source folder not found: {SOURCE_DIR}")
        return

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    image_files = [
        path for path in SOURCE_DIR.iterdir()
        if path.is_file() and path.suffix.lower() in SUPPORTED_EXTENSIONS
    ]

    if not image_files:
        print(f"No supported image files found in: {SOURCE_DIR}")
        return

    success = 0
    failed = 0

    for source_path in image_files:
        output_path = OUTPUT_DIR / source_path.name
        try:
            resize_image(source_path, output_path)
            success += 1
            print(f"Processed: {source_path.name}")
        except UnidentifiedImageError:
            failed += 1
            print(f"Skipped (not a valid image): {source_path.name}")
        except Exception as exc:
            failed += 1
            print(f"Failed: {source_path.name} -> {exc}")

    print(f"Done. Success: {success}, Failed: {failed}")
    print(f"Output folder: {OUTPUT_DIR}")


if __name__ == "__main__":
    main()
