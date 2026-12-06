# Week 6 continuation — RTDP and MCTS sources

Open the [six-page companion PDF](../RTDP_AND_MCTS_BOARD_NOTES.pdf).
Use the [continuation teaching guide](../TEACHING_NOTES_SEARCH.md) for the
45-minute session that first finishes PI/MPI from the existing handout.
The new material is approximately 20–25 minutes; there is no live demo.

## Content and lecture assets

[rtdp_mcts_board_notes.tex](rtdp_mcts_board_notes.tex) is the editable content
source. It uses the earlier handout's 14-point Latin Modern text, A4 paper,
white background, and vector equations. The three lecture crops are
embedded as 300-DPI PNGs; they retain their original appearance and text.

- Page 1: RTDP algorithm and intuition, without a numerical walkthrough.
- Page 2: the four-phase MCTS picture and outer loop.
- Page 3: separate selection and expansion algorithms, including UCB.
- Page 4: separate rollout and backpropagation algorithms.
- Page 5: one complete MCTS simulation on Ronen's slide-47 graph, with simple
  rollout assumptions and a before/after statistics table.
- Page 6: the VI / MPI / RTDP / MCTS comparison table only; no body text follows it.

The professor's supplied `12-SearchInMDPs.pdf` is the source. Algorithm and
diagram crops are in `assets/`; [sources.json](assets/sources.json) records
the source hash, image hashes, crop bounds, resolution, and page mapping.
Printed slide 7 is physical PDF page 7 (first occurrence); printed slide 45
is physical page 47; the worked graph on slide 47 is physical page 49.
The four-phase MCTS crop retains the original attribution to
Browne et al., *A Survey of Monte Carlo Tree Search Methods*, IEEE TCIAIG, 2012.
The four algorithm blocks unpack the recursive UCT procedure on printed
slides 48–49 into the four phases from slide 45.
The slide-47 graph supplies the existing counts, means, UCB scores, and selected
path. The subsequent rollout return 1, zero selected-edge rewards, gamma 1,
and resulting updates are explicitly labeled TA extensions, not slide data.

## Build the PDF

Use Tectonic 0.17.0, as in the prior handout. From the repository root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File week06_mdps/search_notes/build.ps1
# Or supply an extracted compiler:
powershell -NoProfile -ExecutionPolicy Bypass -File week06_mdps/search_notes/build.ps1 -Compiler C:\tools\tectonic.exe
```

The builder finds an installed compiler or the workspace cache at
`.cache/week06-tex/tectonic.exe`, and reuses `.cache/week06-tex/bundle` unless
`TECTONIC_CACHE_DIR` is already set. The first build may download TeX support
files. The compiler can be obtained from the
[official Tectonic release](https://github.com/tectonic-typesetting/tectonic/releases/tag/tectonic%400.17.0).

Compilation writes into ignored `build/`. The script rejects overfull boxes,
missing characters, or a page count other than six before copying the result
to `../RTDP_AND_MCTS_BOARD_NOTES.pdf`. It never invokes the prior handout builder
or the slideshow builder. Existing PDFs are not regenerated.

On other systems, create `build/` and run
`tectonic --keep-logs --outdir build rtdp_mcts_board_notes.tex` from this directory.
Check the log and page count before copying the PDF to its public destination.

## Optional review and asset extraction

The review script uses the existing
[review requirements](../board_notes/requirements-review.txt) (NumPy and PyMuPDF),
though this companion's numerical checks themselves use Python's standard library.

```powershell
python -m venv .cache/week06-search-review-venv
.cache/week06-search-review-venv/Scripts/python.exe -m pip install -r week06_mdps/board_notes/requirements-review.txt
.cache/week06-search-review-venv/Scripts/python.exe week06_mdps/search_notes/verify.py --render
```

The script checks figure provenance, arithmetic, statistics bookkeeping,
six-page structure, geometry, required algorithm headings, MPI inclusion,
the worked simulation's counts/means, and the absence of text below the final table.
It generates `build/verification.json` and, with `--render`, all six page
images in ignored `preview/`. On the initial build it also checks the saved
pre-build hashes of all existing Week 6 material files. A later checkout can
use version control to confirm existing files were preserved.

Re-extract the PNGs only if needed, with the same supplied source PDF:

```powershell
python week06_mdps/search_notes/extract_assets.py C:\Users\gilad\Downloads\12-SearchInMDPs.pdf
```

The committed crops suffice to rebuild; access to Downloads is not required.
See [VALIDATION.md](VALIDATION.md) for completed checks and rehearsal limits.
