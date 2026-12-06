"""Extract the requested lecture crops, without changing their content.

Usage: python extract_assets.py path/to/12-SearchInMDPs.pdf
Requires PyMuPDF. The PDF itself is not copied into the repository.
"""
import argparse
import hashlib
import json
from pathlib import Path

import pymupdf


HERE = Path(__file__).resolve().parent
SPECS = (
    # Normalized bounds: retain the whole algorithm panel including its shadow.
    ("rtdp_slide07.png", 6, 7, (0.060, 0.130, 0.943, 0.666)),
    # Retain the four-phase diagram and its original Browne et al. caption.
    ("mcts_slide45.png", 46, 45, (0.150, 0.170, 0.865, 0.646)),
    # Keep the selection-example graph and explanation, excluding slide furniture.
    ("mcts_example_slide47.png", 48, 47, (0.060, 0.160, 0.950, 0.815)),
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pdf", type=Path)
    args = parser.parse_args()
    doc = pymupdf.open(args.pdf)
    assets = HERE / "assets"
    assets.mkdir(exist_ok=True)
    manifest = {"source_filename": args.pdf.name,
                "source_sha256": hashlib.sha256(args.pdf.read_bytes()).hexdigest(),
                "render_dpi": 300, "crops": []}
    for name, index, printed_slide, fractions in SPECS:
        page = doc[index]
        assert f"{printed_slide} / 49" in page.get_text()
        w, h = page.rect.width, page.rect.height
        crop = pymupdf.Rect(fractions[0] * w, fractions[1] * h,
                           fractions[2] * w, fractions[3] * h)
        path = assets / name
        pix = page.get_pixmap(dpi=300, clip=crop, alpha=False)
        pix.save(path)
        manifest["crops"].append({"file": name, "printed_slide": printed_slide,
                                  "physical_pdf_page": index + 1,
                                  "normalized_bounds": list(fractions),
                                  "pixels": [pix.width, pix.height],
                                  "sha256": hashlib.sha256(path.read_bytes()).hexdigest()})
    (assets / "sources.json").write_text(json.dumps(manifest, indent=2) + "\n")
    print(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    main()
