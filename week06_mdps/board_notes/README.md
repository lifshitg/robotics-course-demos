# Week 6 worked board notes

Open [MDPS_BOARD_NOTES.pdf](../MDPS_BOARD_NOTES.pdf) for the 14-page theoretical
session. Pages 1–12 are the 40-minute core; pages 13–14 are optional LP intuition.
The [theory teaching guide](../TEACHING_NOTES_THEORY.md) gives board order,
timings, worked answers, and cuts. No classroom software is required.

## Edit and rebuild

Edit [mdps_board_notes.tex](mdps_board_notes.tex), the sole content source.
Explicit page breaks keep the page references stable. It uses 14-point Latin
Modern text on white A4 pages; formulas are vector text, not screenshots.

Use Tectonic 0.17.0 (the version used for the initial build), available from
the [official Tectonic releases](https://github.com/tectonic-typesetting/tectonic/releases/tag/tectonic%400.17.0).
Its first run downloads the TeX support bundle; subsequent builds use its cache.
No global installation is required: an extracted executable works.

From the repository root on Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File week06_mdps/board_notes/build.ps1
# Or supply an extracted compiler explicitly:
powershell -NoProfile -ExecutionPolicy Bypass -File week06_mdps/board_notes/build.ps1 -Compiler C:\tools\tectonic.exe
```

The script also recognizes a compiler in the ignored workspace cache
`.cache/week06-tex/tectonic.exe`. It compiles into ignored `build/`, rejects
overfull boxes/missing characters or a page count other than 14, then copies
the result to the public PDF. It does not run the legacy slide builder.
The support bundle is cached under `.cache/week06-tex/bundle`, unless
`TECTONIC_CACHE_DIR` is already set.

On other systems, run `tectonic --keep-logs --outdir build mdps_board_notes.tex`
from this directory after creating `build`, check the log/page count, and copy
`build/mdps_board_notes.pdf` to `../MDPS_BOARD_NOTES.pdf`.

## Source alignment

The content was checked against Ronen I. Brafman's supplied `10-MDPs.pdf`
(Lecture 10: From Deterministic Planning to MDPs) and `11-SolveMDP.pdf`
(Lecture 11: Solving Markov Decision Processes). Footers cite **printed slide
numbers**, not physical PDF pages; both PDFs contain repeated slide builds.
These source PDFs stay in the user's Downloads directory and are not required
to rebuild. The delivery model comes from the existing TA, and the one-state
loop is a supplementary calculation, not a professor-assigned exercise.

The professor's expected reward `R(s,a)`, reward-after-action indexing, and
evaluation–improvement PI ordering are retained. Iterative policy evaluation
first appears on page 6, in the VI section. The MPI identity makes precise the
lecture's `m=1` connection under its greedy-then-evaluate ordering.
Page 2 defines V and Q and shows both directions of their relationship, including
fixed-policy and optimal values. Page 3 contains a native TikZ vector diagram
of the delivery model and explicitly named Bellman expectation/optimality
equations. TikZ is supplied by the same Tectonic support bundle.

## Review

After rebuilding, inspect all pages for layout and rehearse the core with a timer.
Use [VALIDATION.md](VALIDATION.md) for the checks completed on the initial build.
The existing slideshow, demo, and teaching notes remain backups and have not
been regenerated.

Optional automated review (Python 3.10+; no effect on classroom dependencies):

```powershell
python -m venv .cache/week06-review-venv
.cache/week06-review-venv/Scripts/python.exe -m pip install -r week06_mdps/board_notes/requirements-review.txt
.cache/week06-review-venv/Scripts/python.exe week06_mdps/board_notes/verify.py --render
```

This independently checks the numerical examples, MPI identity, stopping bounds,
PDF page count, text placement, and the requested page-5/page-6 topic boundary.
It writes `build/verification.json` and renders all 14 pages into `preview/`.
On the initial build it also compares every original Week 6 file against an
ignored pre-build SHA256 snapshot; on another checkout use version control to
confirm backups are unchanged.
