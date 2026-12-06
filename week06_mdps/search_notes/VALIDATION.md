# RTDP / MCTS companion — validation

Validated on 2026-11-26 against Ronen I. Brafman's supplied Lecture 12,
`12-SearchInMDPs.pdf`.

## PDF and lecture figures

- Built with Tectonic 0.17.0: exactly six A4 portrait pages, 14-point document
  class, white pages, embedded Latin Modern fonts, and vector equations.
- Final TeX log contains no overfull boxes, underfull-box warnings, or missing
  characters. The Windows Fontconfig configuration diagnostic did not prevent
  the named TeX fonts from being embedded and rendered.
- Rendered all six pages at 1.5× scale. Pages 1–4 were inspected at full size
  on the initial build; the new worked example and table-only final page were
  inspected at full size after this revision. Pages 2–3 only change their timing labels.
  The figures, source captions, algorithm blocks, equations, and comparison
  table are readable; no clipping or overlaps were found.
- RTDP uses the requested algorithm panel from printed slide 7, first
  occurrence at physical PDF page 7. Crop: 1336×609 pixels at 300 DPI.
- MCTS uses the requested four-phase diagram from printed slide 45, physical
  PDF page 47. Crop: 1082×541 pixels at 300 DPI. The original Browne et al.
  attribution is fully visible and retained. The crops preserve source
  appearance; no diagram or algorithm text was reconstructed or changed.
- The new worked-example graph is taken from printed slide 47, physical page
  49, at 1347×744 pixels and 300 DPI. Its counts, means, UCB scores, blue path,
  and explanation are preserved. Page 5 adds a complete four-phase simulation
  with clearly labeled TA assumptions for its rollout and backpropagation.
- `assets/sources.json` records the source PDF hash, exact crop coordinates,
  page mapping, image hashes, and resolution. The cropped assets suffice to
  rebuild without the source PDF or access to Downloads.
- Automated checks confirm six numbered pages, source footers, in-page text
  geometry, high-resolution figure embedding on pages 1, 2, and 5, the four phase
  explanations, four algorithm headings, and MPI in the comparison. A geometry
  check verifies that there is no body text below the final comparison table.

## Algorithm and numerical checks

The algorithms follow the RTDP and recursive UCT material in printed slides
7 and 46–49. The four MCTS phases have been separated for teaching while
keeping one consistent recorded path and remaining simulation depth.

| Check | Result |
| --- | --- |
| UCB, using the lecture's illustrative counts/means | Scores approximately `1.01, .94, .64`; first action selected |
| UCB at `s1` in the worked example | Scores approximately `1.17, 1.02`; `b1` selected |
| One return-1 sample added to the selected actions | `a1`: count 7, mean .742857; `b1`: count 3, mean .866667 |
| Worked-example state counts | `s0`: 11; `s1`: 4; unselected branches unchanged |
| Unvisited-action convention | Tried first, without dividing by zero or taking `log(0)` |
| Running averages | Match direct batch averages over six return samples |
| Two sampled returns `10, -10` | Counts `1, 2`; means `10, 0` |
| Reverse-path discounting, rewards `-1, 8`, gamma .9 | Continuation becomes 8 at detour and 6.2 at root |
| Nonzero leaf continuation 4, rewards `2, 3`, gamma .9 | Child return 6.6; root return 7.94 |
| Visit bookkeeping | Each node count equals the sum of its action counts |
| Expected backup versus realized sample | Risky expectation 6 differs from either realized outcome `10` or `-10` |
| Depth cutoff | Zero continuation can omit later rewards; no infinite-horizon or finite-budget optimality guarantee claimed |

Selection tries unvisited actions before UCB and samples nature's outcome.
Expansion initializes one new tree node, not all successor outcomes. The root
is initialized before search. Rollout uses uniform random applicable actions
and terminal/depth-zero continuation. Backpropagation discounts once per tree
edge, uses the incremented action count, and updates only the recorded tree
path. Equal world states at different depths have separate tree statistics.
The final root recommendation uses visit counts, not exploration bonuses.

RTDP remains an algorithm-and-intuition explanation, without a numerical
walkthrough or LRTDP section. Its sampled trajectory is explicitly distinguished
from its full expectation backup. The final table compares VI, MPI, RTDP,
and MCTS, with no separate PI row. MPI remains in the final comparison table;
the earlier handout retains the `m=1` derivation. All former recap material
below the companion's final comparison table has been removed.

The worked simulation uses gamma 1, zero rewards on selected tree edges, and
a terminating rollout with sampled return 1; these additions are not attributed
to the source slide. The small before/after table rounds averages to two decimals.

## Preservation and teaching limits

All **30 pre-existing Week 6 material files** in the pre-build snapshot retain
their SHA256 hashes. The snapshot excludes generated build files, page previews,
and Python caches; it includes the previous MDP PDF/source, teaching guides,
original slideshow PDF/PPTX and sources, demo code and fallback images.
No existing Week 6 builder was run. Only new companion files and repository
navigation were added or updated.

The companion's estimated teaching time is 24 minutes; the guide reserves
15 minutes to finish PI/MPI and six minutes for questions in a 45-minute
session. These are preparation budgets. A timed board rehearsal and classroom
projector check have not been performed. No live demo is required.

Reproduce checks with [verify.py](verify.py), following [README.md](README.md).
Detailed results are written to ignored `build/verification.json`; rendered
pages are in ignored `preview/`.
