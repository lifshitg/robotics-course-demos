# Week 8 — Model-Free Prediction and Control

The primary material is a [compact, 12-page worked PDF](MODEL_FREE_PREDICTION_AND_CONTROL_NOTES.pdf),
supported by an [instructor guide](TEACHING_NOTES_THEORY.md). It replaces the
Q-learning-only slideshow for the main session. Students have already attended
the supplied lectures: this is 40 minutes of reinforcement/worked examples plus
five minutes for comparison and questions. There is no live demo or appendix.

## Coverage before teaching sequence

- Foundations: model-based/model-free learning; prediction/control; trajectories,
  reward indexing, returns, V and Q.
- Statistics: empirical expectations, incremental means, step sizes, bias/variance,
  consistency/strong consistency, LLN and separating counterexamples.
- Importance sampling: distribution mismatch, coverage, likelihood ratios,
  estimator properties and variance.
- MC prediction: first/every visits, correlations and bias distinctions,
  incremental algorithms, complete episodes and Blackjack.
- TD prediction: targets/errors, bootstrapping, terminal handling, Driving Home,
  MC/TD tradeoffs, random walk, batch A/B, certainty equivalence and Markov property.
- Multi-step prediction: DP/MC/TD/search backup relationships, n-step returns,
  lambda-returns, accumulating traces, forward/backward views, endpoint cases,
  telescoping, offline equivalence, online differences and true-online extension.
- MC control: generalized policy iteration, Q-based improvement, greedy and
  epsilon-greedy improvement, exploration probabilities, MC loop, GLIE,
  convergence assumptions, changing-policy caveat and Blackjack control.
- SARSA: algorithm, on-policy learning, step-size/convergence conditions,
  Windy Gridworld, n-step SARSA, SARSA(lambda) and state–action traces.
- Off-policy learning and Q-learning: behavior/target policies, experience reuse,
  MC/TD importance correction, greedy target/algorithm/convergence, shared
  SARSA comparison, Cliff Walking and Bellman/DP correspondences.

## Page structure and time budget

| Page | Content | Minutes |
| --- | --- | ---: |
| 1 | Foundations, notation, incremental estimation | 3 |
| 2 | Statistics, consistency and importance sampling | 4 |
| 3 | MC prediction and repeated-state worked returns | 4 |
| 4 | TD(0), Driving Home, numerical update and MC/TD comparison | 5 |
| 5 | Batch A/B example and unified backup view | 3 |
| 6 | n-step returns and finite-episode lambda-return | 4 |
| 7 | Traces, telescoping and equivalence qualifications | 3 |
| 8 | GPI, epsilon-greedy improvement, MC control and GLIE | 4 |
| 9 | SARSA, n-step SARSA and SARSA(lambda) | 4 |
| 10 | Off-policy correction, Q-learning, shared update and Cliff Walking | 6 |
| 11–12 | Final comparison matrix and questions | 5 |
| **Total** | | **45** |

## Compact student notes

Use ten A4 portrait pages with 12-point body text and two final landscape pages
with an 11-point comparison matrix. No separate cover or contents page.
Each page has a numbered heading, bookmark and source references. Equations and
algorithms are selectable vector text. Reuse one trajectory rather than
reintroducing examples for every method; proofs supply their key argument and
assumptions. Secondary lecture examples receive concise treatment.

Worked results: returns 5.23 and 3 for repeated visits to S; one-episode
every-visit mean 4.115; first selected constant-step MC update 2.646; TD update
2.52; n-step targets 4.6/4.42/5.23; lambda=0.5 target 4.7125; frozen-value
forward/backward total change 0.7425; SARSA/Q-learning 1.98/2.52; epsilon-greedy
probabilities 0.85/0.05/0.05/0.05. The instructor guide explains when to reset
the estimates and distinguishes sample means from constant-step updates.

The final matrix covers 14 methods/variants: DP evaluation, VI, first/every-visit
MC, TD(0), n-step TD, TD(lambda), importance-sampled MC/TD prediction, MC
control, SARSA, n-step SARSA, SARSA(lambda), Q-learning. Columns compare purpose,
data/model, target, horizon/bootstrap, update timing, policy relationship and
limitations. Qualifications appear before the final table; no body text follows it.

## Deliverables and validation

The [source/build guide](notes/README.md) documents LaTeX, the Tectonic build,
figure provenance and independent verification. Check the 12-page count,
orientations, bookmarks, body/table font sizes, text geometry, all numerical
examples, finite-episode weights, terminal behavior, importance-correction
expectations and forward/backward identities. Render and inspect every page.
Report actual checks separately from an unperformed classroom rehearsal.

Preserve the legacy Q_LEARNING PDF/PPTX, original teaching notes, slide sources
and all demo files. They retain old schedules and narrower content; the new
handout/guide take precedence. The new build never invokes the legacy slide
builder, which still regenerates its own old presentation plan.
