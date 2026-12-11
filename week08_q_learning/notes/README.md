# Week 8 — compact worked notes

The primary material is [Model-Free Prediction and Control](../MODEL_FREE_PREDICTION_AND_CONTROL_NOTES.pdf):
**12 pages total**, ten portrait teaching pages followed by two landscape
comparison pages. Body text is 12 points; the final tables use 11 points.
There is no cover-only page, appendix, hidden material or live demo.
The [instructor guide](../TEACHING_NOTES_THEORY.md) supplies the 45-minute route,
worked answers, delivery cautions and preparation checklist.

## Sources and structure

Edit [model_free_notes.tex](model_free_notes.tex), the sole student-content
source. Explicit breaks keep page references stable. Equations, algorithms
and tables are selectable vector text; the one lecture figure is a 300-DPI crop.
PDF bookmarks link to each of the twelve sections.

| Abbreviation in PDF | Supplied source | Coverage |
| --- | --- | --- |
| Brafman 14 | Ronen I. Brafman, Lecture 14: Model-Free Prediction, `14-MFPredictionA.pdf` | 35 physical pages; statistical background, importance sampling, MC and TD(0) |
| Silver prediction | David Silver, Lecture 4: Model-Free Prediction, `Silver-MFPrediction.pdf` | 50 physical pages; prediction, batch learning, multi-step returns and TD(lambda) |
| Silver control | David Silver, Lecture 5: Model-Free Control, `15-MFControl.pdf` | 43 physical pages; MC control, SARSA, off-policy learning and Q-learning |

All references use **physical PDF pages**; Brafman's repeated builds make these
different from printed slide numbers. Page footers identify source ranges.
The reference graph on handout page 4 comes from Silver prediction page 19;
[assets/sources.json](assets/sources.json) records source/image hashes, crop
bounds and resolution. The image is cropped, without changing its graph content.
Source PDFs remain outside the repository. The committed asset suffices to rebuild.

The repeated-state trajectory, lambda/traces arithmetic and shared SARSA/Q-learning
numbers are TA additions. Lecture examples retain their source identity.
The comparison ends the document and covers 14 named methods/variants, including
DP reference methods. Coverage is intentionally concise; no full proofs or
true-online implementation are included.

## Build

Use Tectonic 0.17.0, as in Week 6. From the repository root on Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File week08_q_learning/notes/build.ps1
# Or pass an extracted compiler:
powershell -NoProfile -ExecutionPolicy Bypass -File week08_q_learning/notes/build.ps1 -Compiler C:\tools\tectonic.exe
```

The builder finds an installed compiler or `.cache/week06-tex/tectonic.exe`,
and uses `.cache/week06-tex/bundle` unless `TECTONIC_CACHE_DIR` is set.
Tectonic's first build may download standard TeX support files.
Compilation goes into ignored `build/`; the builder rejects overfull boxes,
missing characters or a page count other than 12 before copying the public PDF.
It never runs the legacy PowerPoint builder or changes the demo.

On other systems, create `build/`, run
`tectonic --keep-logs --outdir build model_free_notes.tex` from this directory,
inspect the log and twelve-page count, then copy `build/model_free_notes.pdf`
to `../MODEL_FREE_PREDICTION_AND_CONTROL_NOTES.pdf`.

## Review

With Python 3.10+ and PyMuPDF installed:

```powershell
python -m pip install -r week08_q_learning/notes/requirements-review.txt
python week08_q_learning/notes/verify.py --render
```

PyMuPDF is only a document-review dependency; it adds nothing to classroom or
demo requirements. The existing Week 6 review requirements also supply it.
Checks use exact rational arithmetic for the worked examples and 36 additional
forward/backward identity cases. They verify importance-correction expectations,
episode boundaries, PDF orientation/font sizes/bookmarks/content/geometry,
figure provenance and the absence of text after the final table.
Results go to ignored `build/verification.json`; page images go to ignored `preview/`.
On the initial build, the verifier also checks hashes of all original Week 8
files except the explicitly replaced presentation plan. On another checkout,
use version control to compare the legacy materials.

To re-extract the figure, only when needed:

```powershell
python week08_q_learning/notes/extract_assets.py C:\Users\gilad\Downloads\Silver-MFPrediction.pdf
```

See [VALIDATION.md](VALIDATION.md) for completed checks and rehearsal limits.
The preserved slideshow, original teaching notes, slide sources and demo retain
their earlier Q-learning-only content and schedules. The new PDF and instructor
guide take precedence for this session.
