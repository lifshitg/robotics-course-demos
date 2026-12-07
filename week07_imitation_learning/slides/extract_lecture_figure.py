"""Extract Lecture 13's original slide-7 diagram without redrawing it."""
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
    with pymupdf.open(args.pdf) as doc:
        page = doc[6]
        if "Three IL Threads" not in page.get_text():
            raise ValueError("Expected Three IL Threads on PDF page 7")
        clip = pymupdf.Rect(28, 65, 338, 197)
        pix = page.get_pixmap(dpi=400, clip=clip, alpha=False)
        image = assets / "three_il_threads.png"
        pix.save(image)
        provenance = {
            "source_filename": args.pdf.name,
            "source_sha256": hashlib.sha256(args.pdf.read_bytes()).hexdigest(),
            "author": "Ronen I. Brafman",
            "lecture": "Lecture 13: Imitation Learning",
            "page": 7,
            "title": "Three IL Threads",
            "page_rect_points": list(page.rect),
            "clip_rect_points": list(clip),
            "dpi": 400,
            "pixels": [pix.width, pix.height],
            "image_sha256": hashlib.sha256(image.read_bytes()).hexdigest(),
            "description": "Original PDF content; title/footer cropped; graph labels, arrows and annotations unchanged.",
        }
        (assets / "three_il_threads_source.json").write_text(
            json.dumps(provenance, indent=2) + "\n", encoding="utf-8"
        )
        print(json.dumps(provenance, indent=2))


if __name__ == "__main__":
    main()
