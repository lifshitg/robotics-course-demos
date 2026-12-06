# Week 6 continuation — RTDP and MCTS

Use [RTDP_AND_MCTS_BOARD_NOTES.pdf](RTDP_AND_MCTS_BOARD_NOTES.pdf) after finishing
policy iteration and modified PI from pages 10–11 of the
[existing MDP handout](MDPS_BOARD_NOTES.pdf). The new companion is six pages,
with approximately 24 minutes of explanation, algorithms, and comparisons.
There is no executable demo or additional homework requirement.

The source is Ronen I. Brafman's supplied `12-SearchInMDPs.pdf`, Lecture 12:
Solving MDPs Using Search. References use **printed slide numbers**. The RTDP
algorithm is cropped from the first occurrence of slide 7 (physical page 7).
The MCTS four-phase figure is from slide 45 (physical page 47), with its
original Browne et al. (2012) attribution retained.
The worked MCTS graph is from printed slide 47 (physical page 49); the rollout
and numerical updates that complete its four phases are clearly labeled TA additions.

## Suggested 45-minute session

| Clock | Material | Board emphasis |
| --- | --- | --- |
| 0–15 min | Existing handout, pages 10–11 | Finish the class PI evaluation–improvement loop, then MPI and why `m=1` is VI. |
| 15–19 min | Companion page 1 | Explain each line of the lecture's RTDP algorithm; distinguish the sampled trajectory from its full Bellman backups. |
| 19–23 min | Companion page 2 | Trace the four MCTS phases on the lecture picture and explain the search–act–observe loop. |
| 23–28 min | Companion page 3 | Explain selection and expansion using UCB, untried actions, and sampled outcomes. |
| 28–34 min | Companion page 4 | Explain rollout and backpropagation; discount from each predecessor and update the average. |
| 34–38 min | Companion page 5 | Walk through one complete simulation on Ronen's example graph; use the printed scores and before/after statistics. |
| 38–39 min | Companion page 6 | Compare VI, MPI, RTDP, and MCTS using the final table. |
| 39–45 min | Questions / buffer | Revisit policy evaluation versus simulated return estimates as needed. |

This is a timing budget, not a completed classroom rehearsal. If PI takes
longer, keep the four-phase picture, UCB, and sample-average update; explain
selection/expansion verbally instead of copying all their lines to the board.
The new material can then fit approximately 20 minutes.

## RTDP: algorithm and intuition only

Do not add a numerical RTDP walkthrough. Project the algorithm crop and trace
one conceptual trial with a finger: restart at `s0`, back up the current state,
choose a greedy action, sample the successor, repeat until terminal.

Explain that `Tr(s,a,s')` is the transition probability formerly written
`P(s'|s,a)`. A backup still maximizes over actions and sums all successor
outcomes. Sampling chooses the next state on the trajectory, not a replacement
for the expectation inside the backup. RTDP therefore still needs the model
for its full backups, even though it avoids updating every state.

For reward maximization, optimism is an upper bound `v0 >= V*`. Zero works
for the nonpositive-reward goal problems described in class, but not for
arbitrary positive rewards. Terminal future values are zero in this convention.
The lecture's final "small changes" line is a practical stopping description;
one unchanged sampled trial is not a global certificate. Trials as displayed
assume termination; practical budgets or trial caps control time in cyclic tasks
without becoming convergence guarantees. Leave LRTDP and convergence proofs out.

## MCTS: make the four algorithms one consistent procedure

The figure's labels are Selection, Expansion, Simulation, Backpropagation.
Keep those names when moving to pages 3–4. MCTS does not require an enumerated
probability table, but `Sim(s,a)` is a generative model, so this does not mean
there is no model access.

Initialize the root as expanded with zero counts and action-value estimates.
Each simulation uses the following sequence:

1. Selection follows expanded tree nodes, trying zero-count actions first
   and otherwise choosing by UCB. After each action, sample an outcome and
   record the tree node, action, and realized immediate reward.
2. Expansion adds the first new nonterminal node at positive remaining depth.
   Initialize its statistics to zero. Do not generate all successor outcomes.
3. Rollout starts at that leaf using its remaining depth. Uniform random
   applicable actions match the lecture's default policy. Terminal states
   and depth zero return zero continuation. A terminal/cutoff leaf needs no
   expansion or rollout beyond that zero result.
4. Backpropagation begins with the leaf rollout return, then traverses only
   the recorded tree path backward. At each edge, apply `G = r + gamma*G`,
   increment both counts, and use the new action count in the mean update.

The root initialization avoids an initial rollout with no recorded root
action. This is a presentation-level decomposition of the recursive UCT
algorithm in slides 48–49, not a claim that the slide presents four separate
functions. Search statistics belong to tree nodes, with remaining depth;
do not merge equal physical states at different horizons. The new leaf's
rollout contributes continuation; it is not recorded as a tree action visit.

`Q(s,a)` is an estimated mean in this algorithm, unlike an exact `Q^pi` from
the previous handout. UCB is `Q + c*sqrt(log N / N_a)`; the exploration constant
has to suit the reward scale. Handle unvisited actions first, avoiding division
by zero and `log(0)`. Never use UCB to choose nature's outcome.

After the search budget, choose the most-visited root action (one of the
lecture's allowed choices), not the action with the largest exploration bonus.
Execute only that action, observe the resulting state, and replan. Use a budget
that permits at least one root action simulation. Equal recommendation counts
can be broken arbitrarily. Depth truncation and finite sampling can change the
ranking; there is no finite-budget optimality guarantee in this handout.

## Backpropagation checks to rehearse

- For return samples `10, -10`, the action averages are `10, 0`; count 2 is
  used in the second update.
- To recall discounting, a two-edge path with rewards `-1, 8`, gamma `.9`,
  and terminal continuation 0 backs up 8 at the second predecessor and
  `-1 + .9*8 = 6.2` at the root. This is an optional reminder, not another
  required worked example in the companion.
- On each tree node, action counts sum to that node's count. Rollout-only
  transitions do not create tree-edge statistics.

## The complete MCTS simulation on page 5

Use Ronen's slide-47 graph as the state of the search after some earlier
simulations. Do not derive square roots in class: the printed UCB scores already
choose `a1` at `s0` (1.01 is largest), then the simulator samples `s1`, where
`b1` has the higher UCB (1.17 versus 1.02). Trace this blue path with a finger.

Pause at the dashed new node. Explain expansion: add it with zero statistics.
For rollout, draw a small dashed continuation from it to a terminal and suppose
the default policy returns 1. To isolate the four phases, use gamma 1 and zero
rewards on the two selected tree transitions. These are explicitly added
assumptions, since the lecture gives search statistics but not a complete
transition/reward model for this graph. The rollout must terminate (and the
finite search-depth limit still applies). This special example is not a
general convergence claim for undiscounted continuing MDPs.

Trace the selected path backward. With those assumptions, both selected actions
receive one more return-1 sample. At `s0`, the count goes 10 → 11; `a1` goes
6 → 7 with mean `(6*.7+1)/7 ≈ .74`. At `s1`, the count goes 3 → 4; `b1` goes
2 → 3 with mean `(2*.8+1)/3 ≈ .87`. Use the table rather than deriving these
ratios on the board. All unselected branches keep their statistics. The new
leaf's rollout does not count as a tree action visit at that leaf.

Finish by explaining that this is one simulation, not a complete solution:
repeat while budget remains, then recommend the most-visited root action.
If we stop immediately after this sample, that is still `a1` (7 visits).

## Comparison

The comparison includes VI, MPI, RTDP, and MCTS. Keep the
three distinctions separate: MPI limits evaluation sweeps, RTDP schedules
full backups along trajectories, and MCTS estimates returns from samples.

The final PDF page intentionally contains only this comparison table, with
no recap, questions, or other body text beneath it. The MPI `m=1` derivation
remains in the earlier MDP handout used at the start of the session.

## Preparation

- Check the figures and equations at the intended projector zoom.
- Rehearse PI/MPI plus the 24-minute continuation with a timer.
- Read [source/build instructions](search_notes/README.md) and
  [validation](search_notes/VALIDATION.md).
- The prior handout, original slideshow, and demo remain available unchanged.
