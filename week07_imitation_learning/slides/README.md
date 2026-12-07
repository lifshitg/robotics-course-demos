# Week 7 slideshow sources

The revised deck follows the supplied **Lecture 13: Imitation Learning** by
Ronen I. Brafman. It has **29 visible slides and no optional or hidden slides**.
Timing is **5 minutes MuJoCo + 27 imitation learning + 8 demo + 5 recap = 45**.
The matching PDF has 29 pages. MaxEnt IRL occupies slides 20–22:
data/notation, the full constrained problem, and the resulting reward. The
slides name Lagrange multipliers as the solution method without a derivation.
GAIL keeps occupancy on slide 23. Slide 24 explains the two learners, and slide 25
shows the full objective and a compact workflow. The objective has a uniform style;
entropy is explained in words, without a separate entropy-definition equation,
term annotations or numerical examples. GAIL takes four minutes and the comparison
table one minute, preserving the 45-minute session.

`content.ps1` defines slide order, section timing, speaker notes and references.
`build_slides.ps1` provides native PowerPoint helpers; `build_body.ps1` generates
the plan and layouts. Equations, diagrams and the comparison table are editable.
The original lecture graph and historical demo comparison are embedded images.

## Rebuild and review

On Windows with installed PowerPoint and an interactive Windows logon, run from
the repository root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File week07_imitation_learning/slides/build_slides.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File week07_imitation_learning/slides/review_slides.ps1
```

Outputs are the existing Week 7 PPTX/PDF, `PRESENTATION_PLAN.md`, 1600×900 slide
previews, five contact sheets and machine-readable validation/review reports.
The builder exports all slides to PDF and reopens the saved presentation.
The reviewer checks ordered titles, complete notes and sources, timing, absence
of hidden slides, PDF pages and embedded graph bytes.
Inspect the previews manually as well as checking PowerPoint text bounds.
`pdf_validation.json` records an additional independent PDF-reader check of
all page titles, page dimensions, the imported graph and its source checksum.

`check_content.ps1` checks original demo source patterns/arithmetic, section
order/timing and graph provenance. `protected_files.json` preserves all ten
original demo-file SHA256 hashes, including the saved comparison and runbook.
Teaching notes are intentionally editable for the new lesson structure.

## Original lecture graph

Deck **slide 9** embeds the actual **Three IL Threads** figure from lecture
**slide 7**, preserving labels, grouping, arrows and annotations. The 400-dpi
crop in `assets/three_il_threads.png` excludes surrounding slide furniture.
`assets/three_il_threads_source.json` records the source PDF checksum, page,
crop coordinates and image checksum. The lecture PDF itself is not copied into
the repository. Normal deck rebuilding uses the saved image and needs no PDF
or Python package.

To re-extract the figure, install `PyMuPDF` in a separate Python environment:

```powershell
python -m pip install PyMuPDF
python week07_imitation_learning/slides/extract_lecture_figure.py 'C:\Users\gilad\Downloads\13-ImitationLearning.pdf'
```

If using a different PDF, confirm that page 7 and the crop still preserve the
complete graph; the script checks the page title. Rebuild and review afterward.

## Runtime validation is separate

The presentation update does not change or execute the simulation. Python is
available by an explicit executable path in this environment, but MuJoCo is not
installed. Source/arithmetic checks are not runtime tests. The existing figure
and success figures are historical. Follow the unchanged demo runbook for setup
and simulation checks on a suitable machine:

```powershell
python -m unittest discover -s week07_imitation_learning/demo -p 'test_*.py' -v
python week07_imitation_learning/demo/demo.py all --output week07_imitation_learning/demo/output/slide-validation
```

Classroom viewer/keyboard/camera rehearsal needs a working OpenGL desktop and
is separate from deck validation. See `VALIDATION_REPORT.md` for checks actually
performed during this revision.
