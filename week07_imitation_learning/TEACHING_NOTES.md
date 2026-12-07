# Week 7 — MuJoCo and Imitation Learning

Use the updated **29-slide deck, with every slide visible**. There are no optional slides.
The 45-minute session follows Ronen I. Brafman's supplied
`13-ImitationLearning.pdf`, **Lecture 13: Imitation Learning**, with the five
sections requested by the instructor. All 34 source slides were read.
The original **Three IL Threads** graph from lecture slide 7 appears on deck
slide 9. The demo remains the existing behavior-cloning reaching example.

## Learning goals

- Explain how a simulator and a policy play different roles.
- Distinguish action matching, reward inference and occupancy matching.
- Identify BC's covariate shift, multimodality and causal-confusion failures.
- Explain what DAgger adds and what interactive expert access costs.
- Explain reward ambiguity, MaxEnt feature matching and GAIL's training signal.
- Separate held-out action error from independent closed-loop performance.

## Sequence and timing

| Deck slides | Topic | Lecture slides | Minutes |
|---|---|---|---:|
| 1–2 | Title and MuJoCo divider | — | 0 |
| 3–6 | MuJoCo: loop, simulation, Gazebo, GPU roles | — | 5 |
| 7 | Imitation-learning divider | 2 | 0 |
| 8–9 | Motivation/setup and original Three IL Threads graph | 4–8 | 3 |
| 10–14 | Behavior cloning and three failure modes | 10–16 | 8 |
| 15–17 | Interactive IL / DAgger | 18–22 | 5 |
| 18–22 | IRL and MaxEnt IRL | 25–30 | 6 |
| 23–25 | GAIL | 32–34 | 4 |
| 26 | Method/resource comparison | 8 | 1 |
| 27–28 | Existing BC demo | Local demo | 8 |
| 29 | Recap and questions | All sections | 5 |
| | **Total** | | **45** |

## Teaching guidance

### MuJoCo: five minutes

MuJoCo is a physics simulator, not a learning algorithm. Trace observation →
controller → forces → physics → observation. Contrast its compact control
workflow with Gazebo's ROS/system/sensor workflow without claiming universal
speed or fidelity advantages.

Separate GPU rendering, policy training and physics stepping. The unchanged demo
uses standard CPU MuJoCo stepping and NumPy fitting. Accelerator implementation
implementation details stay outside the lesson; there is no installation/API tutorial.

### Motivation and the three threads

Assume an MDP, expert demonstrations and an unobserved reward. The learner seeks
expert-like behavior. A useful expert can be a person, controller or planner.

On **slide 9**, trace the professor's original graph: BC and DAgger use action
labels, GAIL matches visitation, and IRL/MaxEnt infer a reward explanation.
Distinguish these **three objectives** from the lecture's **five sections**.
Ask: “What resources do we actually have: recordings, a queryable expert, or a
simulator?” Return to that question in the comparison table.

### BC: explain the loss and the three failures

Fit expert state–action pairs by likelihood or, for an appropriate continuous
predictor, squared error. Our affine demo uses least squares. Offline means that
fitting needs only the collected dataset; collection and evaluation are separate.

- **Covariate shift:** actions change future inputs. The conceptual path diagram
  is not an observed failure of this demo. The worst-case `O(εT²)` analysis uses
  expert-state disagreement and bounded per-step costs, not action MSE.
- **Multimodality:** left/right obstacle avoidance can both work while their mean
  collides. A single Gaussian is not a general remedy for separated modes;
  represent multiple modes and maintain coherent behavior over time.
- **Causal confusion:** pedestrian → braking → dashboard indicator. An indicator
  can predict expert actions without being the right cause of a new decision.

BC remains a strong baseline. Mention label-preserving augmentation, recovery
data, uncertainty/fallbacks and rollout evaluation as mitigations, not guarantees.

### DAgger: corrective labels on learner states

Follow lecture slide 19's loop: roll out → query the expert → aggregate → retrain.
Explain the decreasing expert/learner mixture from lecture slide 20. A label is
the expert action for a visited state, not necessarily the action executed there.

The informal `J(π̂) ≤ J(π_E) + uTε_N + O(1)` guarantee assumes suitable no-regret
learning and the reduction conditions. It concerns an appropriate/best iterate,
not automatically the final model. The losses in BC and DAgger use different
state distributions, and linear horizon dependence assumes bounded `u`.
Do not claim finite data eliminates every unfamiliar state or that arbitrary
Follow-the-Leader training is always no-regret.

Expert availability, labeling effort and risky learner rollouts are the costs.
Human interventions or selective queries can reduce the burden. DAgger is
explained here but not implemented in the demo.

### IRL and MaxEnt IRL

IRL infers a reward explanation and then uses planning/RL to obtain a policy.
Rewards may transfer if features and task intent remain meaningful; transfer is
not automatic. Zero reward, positive scaling and potential shaping illustrate
non-uniqueness. Shaping invariance requires appropriate discount/boundary
conditions, including treatment of terminal potentials.

Teach MaxEnt in **three one-minute slides**, following the professor's sequence:

- **Slide 20 — data and notation (lecture 27):** given `N` expert trajectories,
  choose state–action features `φ(s,a)`, such as obstacle distance and speed.
  Define `Φ(τ)` as the discounted feature total of one trajectory and `μ̂_E` as
  the average of these totals over the demonstrations. The unknown is `p(τ)`,
  a distribution over feasible trajectories. We want its expected feature
  totals to match the expert average.
- **Slide 21 — the problem (lecture 28):** maximize
  `H(p) = −Στ p(τ) log p(τ)` subject to `E_p[Φ(τ)] = μ̂_E`,
  `Στ p(τ) = 1`, and `p(τ) ≥ 0`. Explain the feature-matching constraint and
  the valid-probability constraints separately. Entropy selects the least
  committed matching distribution: favor trajectories only as required by
  the observed feature totals. Assume **deterministic dynamics**, as in the
  professor's setup.
- **Slide 22 — solution and reward (lecture 29–30):** explicitly say the
  constrained problem is **solved using Lagrange multipliers**, then state
  the result without writing a Lagrangian, derivatives, or solution steps.
  Show `p_w(τ) = exp(wᵀΦ(τ))/Z(w)`; `Z(w)` sums the numerator over feasible
  trajectories to normalize probabilities. Interpret the feature-constraint
  multipliers `w` as reward weights in `R_w(s,a) = wᵀφ(s,a)`.
  Then `wᵀΦ(τ)` is discounted return, so higher-return trajectories are more
  likely, not mandatory. These weights need not be unique.

### GAIL and comparison

Occupancy is an expected discounted state–action visit count. Within the same
MDP, matching occupancy matches return under every bounded state–action reward.
Actual training approximates this from samples.

Use **one minute for occupancy (slide 23), one minute for the learners (slide 24),
and two minutes for the objective/workflow (slide 25)**.

Slide 24 introduces the two trained models in separate panels:

- **Discriminator D:** receives expert and current-learner state–action pairs,
  learns expert = 1 and learner = 0, and predicts expert probability.
  **Update D while keeping the policy fixed.**
- **Policy π:** produces actions/rollouts and learns to receive higher rewards
  for expert-like behavior. Its entropy bonus encourages stochasticity and
  exploration. **Update π while keeping D fixed.**

Slide 25 shows the professor's full minimax objective plainly across two lines,
including `−λH(π)`, with no color-coded terms or term annotations. D maximizes
the classification terms. With D fixed, the expert expectation is constant
with respect to π; minimizing the learner expectation corresponds to maximizing
the learned reward `r_D = −log(1−D)`. Minimizing the negative entropy term
encourages higher policy entropy; λ controls the bonus strength. Explain entropy
in words only, without adding a separate definition equation or numerical example.
The expectations use expert/learner state–action distributions; the professor's
`d_π = (1−γ)ρ_π` normalizes discounted occupancy for γ < 1.

Trace the compact workflow: collect current-policy rollouts → train D using
learner pairs plus stored expert demonstrations (π fixed) → improve π using
reward plus entropy (D fixed) → repeat with fresh learner rollouts. There is
no separate environment box.

The expert supplies stored demonstrations, not fresh action labels as in DAgger.
The reward changes during training; GAIL learns a policy rather than recovering
a fixed transferable task reward.

On slide 26 use one minute to compare policy/reward output, expert queries and environment needs.
“No interaction” for BC refers to fitting, not evaluation. IRL may use a model
instead of sampled interaction. All methods can be assessed in rollouts.

## Eight-minute classroom demo

Follow the unchanged [runbook](demo/README.md); prepare artifacts before class.

1. **2 minutes — expert (slide 27):** show one expert rollout, identify body and
   target, and distinguish observations from force commands.
2. **2 minutes — data/fitting (slide 28):** inspect a recorded pair, show collection
   and training commands, held-out MSE and learned weights. Use prepared outputs
   if a live command would delay the lesson.
3. **4 minutes — learner/comparison (slide 28):** show the independent learner on
   the same test start, compare all controllers, then distinguish action MSE and
   task success. The saved figure is the viewer fallback.

The 1 kg body moves in x/y using two slide joints, with gravity disabled and no
ground-contact motion. Observation is `[target_x−x, target_y−y, velocity_x,
velocity_y]`; actions are two forces clipped to ±10 N. The expert applies
`4 × position_error − 3 × velocity`. For example,
`[0.3, −0.2, 0.1, 0] → [0.9, −0.8]` N. Physics is 100 Hz; control is 50 Hz.

Collect 100 five-second episodes/25,000 pairs (seed 7), split by whole episodes:
80 training and 20 validation. Fit an affine policy from labels without providing
expert gains. Test expert/learner/zero on 20 fresh shared seed-42 cases. The learner
acts from its current observations without querying the expert or replaying actions.

Success requires distance <0.03 m and speed <0.05 m/s at all 26 control samples
from 4.50 to 5.00 s. Historical documented results are expert 20/20, learner 20/20,
zero 0/20; these are **not newly measured by rebuilding the presentation**.
This favorable affine example is not a demonstration of general robustness or
of DAgger, IRL or GAIL. Development GUI issues remain documented in the runbook.

## Preparation and recap

- Read lecture slides 4–8, 10–22 and 25–34; rehearse the graph on deck slide 9.
- Review the equation assumptions above and the complete per-slide speaker notes.
- Prepare the existing collect/train/evaluate artifacts in a separate output
  directory using the runbook's `--output` option consistently.
- Rehearse the viewer and eight-minute sequence on the classroom OpenGL desktop.
- Keep the saved comparison image and console trace available.
- Ask why BC can validate well yet fail, what DAgger labels, why IRL rewards are
  ambiguous, and how GAIL obtains its reward.

HW4 later uses a separate MuJoCo continuous-control task. This session supports
state/action understanding and evaluation; it adds no homework requirements.

See [slide sources and rebuild instructions](slides/README.md) and the generated
[presentation plan](PRESENTATION_PLAN.md) for exact slide notes and references.
