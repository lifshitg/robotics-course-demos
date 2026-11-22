# Week 6 — Solving MDPs on the board

Use the [worked PDF](MDPS_BOARD_NOTES.pdf) as a reference or project one page at
a time and zoom into the current calculation. It is a complete set of notes,
so pause for predictions before exposing the answers. Teach from the board;
there is no live demo in this version.

The source lectures are Ronen I. Brafman's `10-MDPs.pdf` and `11-SolveMDP.pdf`.
References below and in the PDF use printed slide numbers. The old
[slideshow](MARKOV_DECISION_PROCESSES.pdf), [PowerPoint](MARKOV_DECISION_PROCESSES.pptx),
[demo](demo/README.md), [teaching notes](TEACHING_NOTES.md), and
[presentation plan](PRESENTATION_PLAN.md) remain available as backups.

## Board order and timing

| Clock | PDF pages | Board work and intended outcome |
| --- | --- | --- |
| 0–7 min | 1–3 | Motivate uncertain outcomes; define the tuple, policy, return, V and Q. Explain the V–Q relationships and delivery graph; name the Bellman equations. |
| 7–14 min | 4–5 | Fix the safe policy, write two equations, solve the matrix, and compare risky. Explain computational scale and the known-model limitation. |
| 14–23 min | 6–7 | Introduce iterative fixed-policy evaluation here. Replace its action choice with a maximum to obtain VI. Work two sweeps, extract the greedy policy, and explain contraction/cyclic convergence. |
| 23–29 min | 8–9 | Reuse the graph: detour-first in-place updates, then single-state asynchronous scheduling and its fairness condition. |
| 29–38 min | 10–11 | Write the class PI algorithm: evaluate then improve. Work risky → safe → stable. Introduce truncated evaluation and derive the exact MPI `m=1` identity. |
| 38–40 min | 12 | Compare methods and ask the four checkpoints. The required lesson ends here. |
| 40–45 min | 13–14, optional | If questions permit, explain primal upper bounds and dual discounted flow using the one-state example. Otherwise spend this time on questions. |

The timing is a preparation budget, not a completed live rehearsal. Reading
every sentence or copying every formula would exceed it. Use the worked text
for revision; write the key equations and numerical updates in class.

## Calculations and teaching cues

### Foundations and direct evaluation

Page 1 now holds the formal Markov property and discounted assumptions.
On page 2, introduce V and Q together: both are expected discounted returns,
but Q forces the first action before following the policy. Computing Q from V
uses the known rewards and transition model; computing V from Q uses the policy's
action probabilities. For a deterministic policy select its action's Q-value;
for optimal values take the maximum instead. Do not use a maximum when evaluating
a fixed policy. Leave expanded derivations for reading if the opening runs long.

Use the compact diagram on page 3 to trace safe and risky. The small dot only
splits the two outcomes of the single risky action; it is not a fifth state.
Double-bordered terminal nodes absorb with zero subsequent reward. The table
under the diagram retains every transition, probability, and reward.
Read the names "Bellman expectation equation" and "Bellman optimality equation"
before writing the corresponding equations, so students can name them later.

Use `R_t` for the reward after `A_t`, matching the professor. The tuple's
`R(s,a)` is an expected immediate reward; realized risky rewards are +10 or −10.
At failure probability 0.2 its expectation is 6. At detour, finish earns 8.
Both absorbing terminals have future value zero because arrival rewards were
already paid. Emphasize that taking an expectation does not promise safe delivery.

Keep state order `[start, detour]` for reduced vectors. Terminal contributions
are substituted as zero, so the reduced policy transition matrices need not
have rows summing to one. Under safe, `P_pi=[[0,1],[0,0]]` and `r_pi=[-1,8]`.
Solve `[[1,-0.9],[0,1]] v = [-1,8]` to obtain `[6.2,8]`. Under risky, the
reduced transition matrix is zero and rewards are `[6,8]`.

**Page 5 does not introduce iterative policy evaluation.** Explain only the
limits of the direct solution: a fixed policy, costly dense systems, potentially
exponential state counts, and missing model information. Ordinary VI/PI still
need model-based backups. Do not imply that avoiding inversion solves unknown dynamics.

### VI and its improvements

On page 6, first write the fixed-policy expectation update, then the maximizing
VI update. Use two columns for old and new values. Ask for the first start
update before writing it: `max(-1+0.9*0,6)=6`. Detour becomes 8. Only the next
synchronous sweep propagates 8 into start, giving 6.2.

Ask which policy is greedy with respect to `[6,8]`: safe, because its new
one-step lookahead is 6.2. Separate the action that produced the stored value
from the greedy action extracted from that vector.

For convergence, explain that successor averaging and maximization preserve
a maximum-difference bound, then multiply by gamma. Define the infinity norm.
If `Delta_k=||v_(k+1)-v_k||_infinity`, the returned new vector's error is at
most `gamma*Delta_k/(1-gamma)`. At gamma zero one backup is exact. The
one-state reward-1 loop has `v_k=(1-gamma^k)/(1-gamma)` and value 10 at gamma .9.
The 1% relative-error counts are 44 sweeps at .9 and 459 at .99; these compare
value accuracy, not the time to find a correct policy.

For in-place VI, update detour to 8 and immediately start to 6.2. Reversing
that order takes another sweep. State the memory saving in value vectors,
not in model storage. Do not reuse a synchronous sweep-change bound for an
arbitrary asynchronous schedule. A full optimality residual gives the general
certificate `||v-V*|| <= ||Tv-v||/(1-gamma)`.

For asynchronous VI, show the danger of updating only start: detour stays zero,
so start remains at the incorrect value 6. The lecture's convergence condition
is infinitely many current-value backups at every state. Explain why selecting
useful states can save computation without dropping this condition.

### PI and modified PI

Write the class algorithm in its original order: initialize policy, repeat
full evaluation and greedy improvement, stop when the policy is unchanged.
On ties, keep the current maximizing action. The worked trace is
`risky / [6,8] -> safe / [6.2,8] -> safe`.
The page-10 calculation connects back to Q: under the old risky policy,
`Q(start,safe)=6.2` and `Q(start,risky)=6`, while `V(start)=6` because the
current policy still chooses risky. Improvement then changes the action.

Explain policy improvement using `T^(new pi) V^(old pi) >= V^(old pi)`.
Repeated evaluation is monotone and converges; finite deterministic policies
and strict improvement on a genuine policy change prevent cycling.

MPI uses the lecture's other ordering: first make the policy greedy with respect
to the current approximate vector, then perform `m` evaluation sweeps starting
from that vector. For `m=1`, expand the greedy action inside the expectation
backup to show `T^(pi_(k+1)) v_k = T v_k`. The two delivery rounds give
`[0,0] -> [6,8] -> [6.2,8]`. Exact evaluation gives PI with shifted initialization/
indexing; an intermediate `m` trades evaluation work against improvement frequency.
An unchanged policy after partial evaluation is not a sufficient stopping check.

### Optional primal and dual

Spend at most two minutes on the primal: constraints bound every action's
one-step value, so `v >= Tv >= T^2v -> V*`. Positive objective weights pick the
smallest feasible vector. Values may be negative; there is no `v >= 0` constraint.

Spend the rest on the dual: occupancy is an expected discounted count, and
outgoing visitation equals initial mass plus discounted incoming flow. With the
one-state self-loop, `x=1+0.9x`, so `x=10`; reward 1 makes the objective 10,
matching the primal. Normalize action occupancies to recover a policy. Strictly
positive alpha gives positive state occupancy; with general initial distributions,
zero-occupancy states allow arbitrary action choices.

For a full model that keeps absorbing terminal states, occupancy sums to
`1/(1-gamma)` including post-termination zero-reward stay actions. An episode
count that stops at termination uses a different convention. The LP pages
use the full-model convention from class.

## If time runs short

Skip pages 13–14 completely first. Next, state contraction and its stopping
bound without proving them, and leave the 44/459 iteration comparison for reading.
Keep the worked VI sweeps, detour-first in-place update, class PI loop, and
`m=1` derivation. Limit asynchronous scheduling to the update and fairness condition.

## Preparation and checks

- Reproduce 6, 8, and 6.2 by hand; rehearse the synchronous/greedy distinction.
- Check that the projected PDF is readable at the planned zoom, with room to annotate.
- Rehearse the core against the 40-minute budget; do not rely on the LP fitting.
- Review [source/build instructions](board_notes/README.md) and [validation](board_notes/VALIDATION.md).
- Keep the original slides and demo ready only if you choose to switch formats.

This session prepares Bellman equations and VI/PI calculations from the course's
HW3 topic list. It does not introduce new assignment requirements or solve an
unprovided homework sheet.
