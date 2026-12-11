# Week 8 — Model-Free Prediction and Control

Use the [12-page worked PDF](MODEL_FREE_PREDICTION_AND_CONTROL_NOTES.pdf) as
the primary material. It is a reinforcement session for students who have
already attended the three supplied prediction/control lectures. Project one
page at a time or zoom to the current calculation. There is no live demo.

The complete student handout includes ten portrait pages and a two-page
landscape comparison matrix. All topic families are in the main document;
there is no appendix. Students can read the fuller explanations afterward:
do not read every sentence aloud or copy every algorithm onto the board.

## Page order and timing

| Clock | PDF page | Classroom emphasis |
| --- | --- | --- |
| 0–3 | 1 | Name prediction and control; bridge reward indexing; derive the incremental mean and common estimate/target/error pattern. |
| 3–7 | 2 | Contrast bias, variance and consistency using the two counterexamples. State strong LLN, then explain the importance ratio and coverage. |
| 7–11 | 3 | Work the repeated-state trajectory. Ask which returns count for first/every visits; show the MC algorithm and identify Blackjack as fixed-policy evaluation. |
| 11–16 | 4 | Use Driving Home to motivate TD, then calculate target 4.6 and update 2.52. Discuss online learning, bootstrapping, episode boundaries and the MC/TD comparison. |
| 16–19 | 5 | Ask for V(A) in the batch A/B example. Explain why MC gives 0 and TD gives 0.75; locate DP/MC/TD by sampling and bootstrapping. |
| 19–23 | 6 | Calculate the three horizons and lambda mixture on the same trajectory. Explain the final episodic weight and endpoint cases. |
| 23–26 | 7 | Define accumulating traces, interpret repeated visits, and show the telescoping idea. Name the exact offline equivalence and ordinary online caveat. |
| 26–30 | 8 | Move from evaluation to improvement using Q. Calculate epsilon-greedy probabilities, read the MC control loop, and define GLIE with its assumptions. |
| 30–34 | 9 | Identify SARSA's actual next action. Extend the target to n steps and traces to state–action pairs. Briefly connect Windy Gridworld and step-size conditions. |
| 34–40 | 10 | Distinguish behavior/target policies and whole-trajectory/one-step correction. Derive Q-learning and calculate SARSA 1.98 versus Q-learning 2.52. Explain Cliff Walking. |
| 40–45 | 11–12 | Use the final table for retrieval questions and synthesis. Finish with the bridge to learned critics and next week's actor–critic material. |

This is a preparation budget, not a completed classroom rehearsal. The dense
page 10 needs the full six minutes. If questions consume time, shorten verbal
discussion of secondary examples and plots; keep the central calculations,
all method families, and the final comparison. The student text remains complete.

## Worked answers and teaching cautions

- **Trajectory:** S → U → S → terminal, rewards 1, 2, 3, gamma 0.9.
  Backward returns are G2=3, G1=4.7, G0=5.23. First-visit MC uses 5.23 for S;
  every-visit uses 5.23 and 3, giving 4.115 for this one-episode sample mean.
  First visit is chronological; a backward implementation must not mistake the
  last visit for the first.
- **One selected MC update:** old V(S)=2, alpha=0.2 gives 2.646 toward G0.
  This is a constant-step update, not the first/every-visit sample-mean result.
- **TD:** initialize V(S)=2, V(U)=4. First target is 1+0.9×4=4.6;
  error 2.6 and new V(S)=2.52. Driving Home uses gamma=1 and time predictions:
  5+35−30=10 for TD, 43−30=13 for MC. Travel cost is minimized; rewards would
  be negative costs in a maximization formulation.
- **Horizons:** restart from the frozen initial estimates V(S)=2, V(U)=4.
  Targets are 4.6, 4.42 and 5.23. At lambda=0.5, weights 0.5, 0.25, 0.25
  give 4.7125. Do not reuse the already updated V(S)=2.52 here.
- **Traces:** also freeze estimates to demonstrate offline equivalence.
  TD errors are 2.6, −0.2, 1; S traces are 1, 0.45, 1.2025. The total
  offline change to S is 0.7425. The forward comparison includes both visits,
  not just the first. Do not claim exact equivalence for ordinary online TD(lambda).
- **Control:** old Q=2, reward=1, gamma=0.9, alpha=0.2, next values
  [4,1,−2,0], with actual next action value 1. SARSA target 1.9 gives 1.98;
  Q-learning target 4.6 gives 2.52. SARSA need not choose a greedy next action.
- **Exploration:** epsilon=0.2 over four actions with one maximizer gives
  0.85,0.05,0.05,0.05, not 0.8 followed by three equal shares of 0.2.
  Two tied maximizers each get 0.45 with uniform greedy tie-breaking.
- **Importance sampling:** target/proposal ratio, never the reverse. For
  state-value MC, multiply action ratios from the current action through the
  last action. The one-step TD formula follows the lecture's target-weighted
  convention; rho×TD-error has the same conditional expectation, but different
  individual updates. Coverage is required for both.
- **Q-learning and importance sampling:** interpret the next-action target as
  correcting from epsilon-greedy(Q) behavior to greedy(Q). For fixed current Q,
  the behavior expectation of [pi_greedy(a'|s') / b(a'|s')] Q(s',a') equals
  the greedy-policy expectation, hence max Q(s',a'). The greedy policy places
  all mass on maximizing actions, including ties. Q-learning evaluates this
  corrected expectation directly rather than explicitly weighting a sampled
  next action. Coverage is still required.
- **Boundaries:** true termination removes the tail, retaining arrival reward.
  External truncation may retain the final-state bootstrap; never propagate
  rewards or traces through an episode reset.
- **Qualifications:** every-visit MC can have finite-sample bias. TD's lower
  variance is typical, not universal. GLIE includes infinite relevant-pair
  visitation; epsilon=1/k alone need not ensure it. Step-size conditions are
  per state–action pair, not merely per global clock tick.

## Final comparison questions

1. Which methods require a model? Which sample, bootstrap, or both?
2. What changes between TD(0), n-step TD and TD(lambda)?
3. Which SARSA target uses the action actually taken? What does Q-learning use?
4. Why do some off-policy prediction methods need importance ratios while
   one-step tabular Q-learning does not?
5. Why can SARSA have better exploratory Cliff Walking returns even though
   Q-learning targets a greedy optimal policy?

## Sources, preparation and backups

Sources are Brafman's `14-MFPredictionA.pdf` and Silver's
`Silver-MFPrediction.pdf` and `15-MFControl.pdf`. PDF footers use **physical
PDF page numbers**, not printed slide numbers: Brafman's lecture has repeated
slide builds. See the [source/build guide](notes/README.md) for the full mapping.
Worked trajectory/control numbers are TA examples. The A/B, Driving Home,
Blackjack, random-walk, Windy Gridworld and Cliff Walking examples come from
the lectures. This creates no new assignment requirement.

Before teaching, calculate the examples, rehearse the timed route, check the
projected figure/table readability, and decide where to pause before revealing
answers. The PDF is fully worked, so zooming or scrolling is needed to hide answers.

The original [Q-learning slides](Q_LEARNING.pdf), [PowerPoint](Q_LEARNING.pptx),
[teaching notes](TEACHING_NOTES.md), and [demo](demo/README.md) are retained as
legacy backups. Their old schedules and narrower scope do not describe this
session. Do not run the legacy slide builder to regenerate the new handout.
