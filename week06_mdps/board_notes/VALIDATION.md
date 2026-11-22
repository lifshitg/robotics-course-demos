# Week 6 theory handout — validation

Validated on 2026-11-22 against the supplied Lectures 10 and 11.

## PDF and source

- Built the final PDF with Tectonic 0.17.0 from `mdps_board_notes.tex`.
- Exactly 14 A4 portrait pages; 14-point document class, white background,
  embedded Latin Modern fonts, selectable text, and vector mathematics.
- Final LaTeX log has no overfull boxes, underfull-box warnings, or missing
  characters. The compiler's Windows Fontconfig configuration diagnostic did
  not prevent the named TeX fonts from being embedded or rendered.
- Rendered all 14 pages at 1.5× scale. Reviewed every page in contact sheets
  on the initial build. After the V/Q and diagram revision, rerendered all 14
  pages and reviewed every modified page (1–4, 6, and 10) at full size.
  No clipped text or overlapping content was found. The fixed footer
  identifies the printed lecture slides.
- Automated text geometry checks pass for every page. Page 5 contains no
  introduction to iterative policy evaluation; page 6 introduces it alongside
  explicit VI formulas. Page 10 contains the class evaluation–improvement
  algorithm. Pages 13–14 are marked optional.
- Page 2 defines Q and V, explains their shared expected-return meaning and
  different first-action conditioning, and gives both conversion directions.
  Its Q-from-V relation explicitly requires the model; fixed-policy averaging
  is distinguished from optimal maximization. The formal Markov property and
  assumptions moved to page 1 to retain the font size and 14-page structure.
- Page 3 contains an inspected native vector diagram with four states,
  a single risky action splitting into two outcomes, and absorbing terminals.
  Labels and the retained transition table agree. Bellman equation titles
  precede the Q relation, V expectation/optimality equations, matrix form,
  and evaluation/VI backup formulas.

## Mathematical verification

`verify.py` constructs full four-state policy systems independently of the
reduced matrices printed in the handout. It confirms:

| Check | Result |
| --- | --- |
| Safe policy, `[start, detour, delivered, failed]` | `[6.2, 8, 0, 0]` |
| Risky policy | `[6, 8, 0, 0]` |
| Q-values at start under the risky policy, `[safe, risky]` | `[6.2, 6]`; current-policy V remains 6 |
| Recover V by policy-weighted Q, safe probabilities `[0, .25, .5, 1]` | Start values `[6, 6.05, 6.1, 6.2]`, matching four independent policy-system solves |
| Optimal V from maximum optimal Q | Matches `[6.2, 8, 0, 0]` |
| Synchronous VI | `[0,0,0,0] → [6,8,0,0] → [6.2,8,0,0] → unchanged` |
| Greedy action extracted from `v1` | Safe |
| Detour-first in-place sweep | `[6.2, 8, 0, 0]` after one sweep |
| Starving detour while updating start | Incorrect start value remains 6 |
| PI improvement and final optimality | Risky improves to safe; safe is stable |
| MPI with `m=1` versus VI | Identical across 51 value vectors; maximum difference 0 |
| Cyclic 1% relative-error sweep counts | 44 at gamma .9; 459 at gamma .99 |
| Synchronous new-vector error bound | Verified on both cyclic discounts over 12 iterates each |
| One-state primal/dual objective | 10, with matching discounted flow |

The stopping bound on page 7 refers to synchronous old/new vectors. The
general full-residual bound is stated separately on page 8. MPI uses greedy
improvement before evaluation, making the `m=1` equivalence exact. Tie retention
is specified for PI, and partial-evaluation policy stability is not used as
an optimality certificate. The dual uses unnormalized discounted occupancy,
including absorbing-state stay actions in the full-model convention.

## Preservation and teaching boundaries

All **56 original Week 6 files** match their pre-build SHA256 hashes, including
the slideshow PDF/PPTX, slide sources, demo code and images, original teaching
notes, and presentation plan. No legacy build script was run. Repository
navigation now links the new theory material and labels the old materials as
backups.

The intended schedule is a 40-minute core plus five minutes for questions or
optional LP intuition. A timed classroom/board rehearsal and projector check
have not been performed. The teaching guide specifies what to omit if the
core runs long. No executable demo is required for this version.

For reproduction, see [README.md](README.md). Detailed numerical and page
geometry results are generated into ignored `build/verification.json`; page
renders are generated into ignored `preview/`.
