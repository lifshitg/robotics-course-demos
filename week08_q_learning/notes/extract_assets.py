"""Re-extract the unmodified lecture figure: python extract_assets.py path/to/Silver-MFPrediction.pdf.

Requires PyMuPDF. Rebuilding the handout uses the committed PNG and manifest;
the source PDF stays outside the repository.
"""
import argparse
import hashlib
import json
from pathlib import Path

import pymupdf


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pdf", type=Path)
    args = parser.parse_args()
    assets = Path(__file__).resolve().parent / "assets"
    assets.mkdir(exist_ok=True)
    with pymupdf.open(args.pdf) as pdf:
        page = pdf[18]
        assert "Random Walk: MC vs." in page.get_text(), "Unexpected source PDF/page"
        bounds = (0.02, 0.22, 0.98, 0.96)
        w, h = page.rect.width, page.rect.height
        clip = pymupdf.Rect(bounds[0]*w, bounds[1]*h, bounds[2]*w, bounds[3]*h)
        image = page.get_pixmap(dpi=300, clip=clip, alpha=False)
        path = assets / "random_walk_comparison.png"
        image.save(path)
    manifest = {
        "source_filename": args.pdf.name,
        "source_sha256": hashlib.sha256(args.pdf.read_bytes()).hexdigest(),
        "author": "David Silver",
        "lecture": "Lecture 4: Model-Free Prediction",
        "physical_pdf_page": 19,
        "render_dpi": 300,
        "normalized_bounds": list(bounds),
        "file": path.name,
        "pixels": [image.width, image.height],
        "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
    }
    (assets / "sources.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(f"Extracted {path.name}: {image.width} x {image.height} pixels")


if __name__ == "__main__":
    main()
