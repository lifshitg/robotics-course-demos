# Week 8 worked notes — validation

Validated on 2026-12-10 against the three supplied PDFs. This report describes
document review and mathematical checks; it does not claim a timed classroom
rehearsal or a new run of the preserved Gridworld demo.

## PDF and visual review

- Built `MODEL_FREE_PREDICTION_AND_CONTROL_NOTES.pdf` with Tectonic 0.17.0.
- Exactly **12 A4 pages**: ten portrait teaching pages and two landscape
  comparison pages. Twelve PDF bookmarks point to pages 1–12 in order.
- The document uses 12-point body text and 11-point table text; extraction
  confirms median prose sizes of 11.96 and 10.96 PDF points respectively
  (the small difference is the TeX/PDF point conversion).
- Mathematics, algorithms and tables are selectable vector text. Latin Modern
  and mathematical fonts are embedded. The final TeX log has no overfull boxes,
  underfull-box warnings or missing-character warnings.
- Tectonic emitted a Windows Fontconfig configuration diagnostic; it did not
  prevent the named TeX fonts from embedding or the PDF from rendering.
- Rendered all twelve pages with PyMuPDF at 1.5× scale and inspected every page.
  After visual review, widened the lecture graph crop to retain all axis labels
  and endpoints, enlarged the graph, separated the source key, and displayed
  the lambda-weight identity on its own line. Rebuilt and rechecked the PDF;
  reinspected the changed pages and the final table page.
- Text geometry checks pass on all pages, including transformed landscape
  coordinates. The final comparison has all 14 named methods/variants,
  consistent column headings, and no body text below the last table.
- The graph on page 4 is an unmodified-content 300-DPI crop from physical page 19
  of Silver's prediction PDF, with a verified SHA256 manifest. It is a lecture
  result, not a new experiment. Source ranges in the handout use physical PDF
  pages, explicitly distinguishing Brafman's repeated slide builds.
- Page 10 explains Q-learning's next-action target as an importance-sampling
  correction from epsilon-greedy(Q) behavior to greedy(Q). The displayed
  equation derives the corrected expectation, the greedy-policy action sum,
  and max Q, with coverage and tied-maximizer qualifications. Q-learning
  evaluates that expectation directly rather than weighting a sampled next
  action. Rebuilt, reran all verification checks, and visually inspected the
  revised page. The PDF remains twelve pages with the same body font size
  and no overflow.

## Independent mathematical verification

`verify.py` uses exact rational arithmetic, including boundary cases, to check:

| Check | Result |
| --- | --- |
| Repeated-state episode returns G0/G1/G2 | 5.23 / 4.7 / 3 |
| First/every-visit observations for S | 5.23 versus 5.23 and 3 |
| One-episode every-visit mean | 4.115 |
| Constant-step MC update for the first selected visit | 2.646 |
| TD target/error/update | 4.6 / 2.6 / 2.52 |
| One/two/three-step targets with frozen initial estimates | 4.6 / 4.42 / 5.23 |
| Equal mixture of one/two-step targets | 4.51 |
| Finite-episode lambda=0.5 target | 4.7125 |
| Frozen TD errors | 2.6 / −0.2 / 1 |
| S eligibility traces | 1 / 0.45 / 1.2025 |
| Forward/backward total offline change to S | Both 0.7425 |
| General telescoping and forward/backward identities | 36 additional cases, including repeated states, episode length 1, gamma=0/0.9/1 and lambda=0/0.5/1 |
| Importance-sampling expectation | Direct and reweighted expectations both 1.4 |
| Target-weighted and error-weighted IS TD forms | Same conditional expected update, different sample updates |
| Epsilon-greedy-to-greedy IS target equals max Q | Six exact-enumeration cases, including unique, tied and all-equal action values |
| Batch A/B solutions | MC A=0; TD A=0.75; both B=0.75 |
| Shared SARSA/Q-learning update | 1.98 / 2.52 |
| True terminal versus external time cap | Terminal omits tail; cap retains final-state bootstrap |
| Four-action epsilon=0.2 probabilities | 0.85 / 0.05 / 0.05 / 0.05 |
| Two tied greedy actions | Each receives 0.45 |
| Incremental mean | Matches exact batch means after each sample |

The checks also verify required content on each page and figure provenance.
They do not constitute proofs of general algorithm convergence. The text states
coverage, task, step-size and online/offline qualifications rather than treating
finite successful calculations as convergence evidence.

## Teaching route, preservation and navigation

- The plan's page budgets sum to **45 minutes**: 40 minutes of explanation and
  worked examples plus five minutes for the final comparison and questions.
- A real timed rehearsal and projector check remain instructor preparation
  tasks. Page 10 has a six-minute allocation; secondary examples are concise.
- The initial SHA256 snapshot confirms **55 original Week 8 files unchanged**,
  excluding only the explicitly replaced `PRESENTATION_PLAN.md`. This includes
  the original PDF/PPTX, all legacy slide sources, original teaching notes,
  demo code, tests, requirements, documentation, images and ignore file.
- The new handout uses its own build path; the old slide builder was not run.
  Old teaching/demo schedules remain clearly labeled as legacy.
- Repository navigation and the TA course plan now identify the broader Week 8
  scope, primary handout, instructor guide, source/build instructions, and
  optional original demo. Local documentation links were checked.

Machine-readable evidence is generated in ignored `build/verification.json`;
rendered pages are in ignored `preview/`. Reproduction commands and dependency
pins are in [README.md](README.md).
