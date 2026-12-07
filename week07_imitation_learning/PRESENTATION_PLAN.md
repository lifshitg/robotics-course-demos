# Week 7 — MuJoCo and Imitation Learning

Lecture 13 revision: **MuJoCo 5 minutes; imitation learning 27 minutes; demo 8 minutes; recap 5 minutes.** English, 16:9, light background and blue/teal accents. 29 visible slides (including two untimed dividers); no optional or hidden slides. MaxEnt IRL follows the professor's data → constrained problem → resulting reward sequence; Lagrange multipliers are named without a derivation. GAIL keeps occupancy on slide 23, explains its two learners on slide 24, and presents a plain objective and compact workflow on slide 25. Entropy is explained verbally, without a separate definition equation or numerical examples. Native editable diagrams/equations; the original professor graph and saved demo comparison are images. Demo files and dependencies remain unchanged.

## Sequence and timing

| Slide | Topic | Section | Minutes |
|---|---|---|---:|
| 1 | MuJoCo & imitation learning | opening | 0 |
| 2 | Part 1 · MuJoCo | opening | 0 |
| 3 | What is MuJoCo? | mujoco | 1.25 |
| 4 | Why simulation for learning? | mujoco | 1 |
| 5 | MuJoCo versus Gazebo | mujoco | 1.25 |
| 6 | GPU compatibility: three jobs | mujoco | 1.5 |
| 7 | Part 2 · Imitation learning | opening | 0 |
| 8 | Why learn from demonstrations? | setup | 1.5 |
| 9 | Three IL Threads | setup | 1.5 |
| 10 | Behavior cloning: supervised learning | bc | 2 |
| 11 | Covariate shift compounds errors | bc | 2 |
| 12 | Multimodal experts: averages can fail | bc | 1.5 |
| 13 | Causal confusion | bc | 1.5 |
| 14 | When BC works—and how to help | bc | 1 |
| 15 | DAgger: label learner-visited states | dagger | 2 |
| 16 | DAgger: from quadratic to linear | dagger | 1.5 |
| 17 | The price: an interactive expert | dagger | 1.5 |
| 18 | IRL: infer the objective | irl | 1.5 |
| 19 | One behavior, many possible rewards | irl | 1.5 |
| 20 | MaxEnt IRL: data and notation | irl | 1 |
| 21 | MaxEnt IRL: the optimization problem | irl | 1 |
| 22 | MaxEnt IRL: from solution to reward | irl | 1 |
| 23 | GAIL: match where and how you act | gail | 1 |
| 24 | GAIL: two learners, two objectives | gail | 1 |
| 25 | GAIL: objective and training workflow | gail | 2 |
| 26 | Compare the learning resources | comparison | 1 |
| 27 | Demo: meet the expert | demo | 2 |
| 28 | Collect → fit → compare | demo | 6 |
| 29 | Recap: what does each method match? | recap | 5 |

## Speaker guidance and visuals

### 1. MuJoCo & imitation learning

Simulate motion. Learn from expert behavior. Timing: 0 minutes. Visual: title.

The 45-minute session includes five minutes MuJoCo, 27 minutes following the five lecture sections, eight minutes of the existing BC demo and five minutes recap. Use the supplied lecture as the technical source and the requested summary as the organizational guide. Show key equations with intuition, without full derivations. The original Three IL Threads graph is on slide 9. The demo implements BC only.

- Ronen I. Brafman, Lecture 13: Imitation Learning (13-ImitationLearning.pdf), 34 slides; supplied PDF reviewed.
- Local: demo/task.py, expert.py, learning.py, demo.py, robot.xml, test_demo.py, README.md and comparison.png. Demo files unchanged; saved results are historical.

### 2. Part 1 · MuJoCo

The simulator supplies dynamics; a controller supplies actions. Timing: 0 minutes. Visual: divider.

Untimed divider. Connect to Gazebo from Week 3. MuJoCo is a simulator, not an imitation-learning algorithm. Scripted and learned controllers can control the same system. Installation, model authoring and simulator APIs remain preparation material.

- https://mujoco.readthedocs.io/en/stable/overview.html

### 3. What is MuJoCo?

A physics simulator for articulated bodies and control. Timing: 1.25 minutes. Visual: loop.

MuJoCo means Multi-Joint dynamics with Contact. Models describe bodies, joints, geometry, actuators and physical properties. Trace observation → controller → forces → physics → new observation. Rendering displays motion separately from physics. MuJoCo does not itself fit our policy. Our demo is a body moving along two slide joints, not an arm.

MuJoCo computes motion. The controller chooses actions.

- https://mujoco.readthedocs.io/en/stable/overview.html
- Local: demo/task.py, expert.py, learning.py, demo.py, robot.xml, test_demo.py, README.md and comparison.png. Demo files unchanged; saved results are historical.

### 4. Why simulation for learning?

Many controlled trials, without repeatedly using hardware. Timing: 1 minutes. Visual: four.

Simulation offers repeatable resets, controlled comparisons and inexpensive trials. Headless state-based experiments need not render every frame. Simulation reduces hardware wear and exploration costs but does not prove real-world safety or transfer. Our BC fitting uses stored labels; MuJoCo interaction collects demonstrations and evaluates control.

- Repeat: Run many experiments.
- Reset: Choose initial conditions.
- Compare: Share scenarios and seeds.
- Scale: Collect parallel rollouts.

Simulation success still depends on the physical model.

- https://mujoco.readthedocs.io/en/stable/overview.html
- https://mujoco.readthedocs.io/en/stable/mjx.html
- Local: demo/task.py, expert.py, learning.py, demo.py, robot.xml, test_demo.py, README.md and comparison.png. Demo files unchanged; saved results are historical.

### 5. MuJoCo versus Gazebo

Choose the simulator around the experiment. Timing: 1.25 minutes. Visual: comparison.

A course-oriented comparison, not a universal speed/fidelity ranking. MuJoCo offers compact control experiments and direct state/action access. Gazebo emphasizes ROS-integrated systems, worlds, sensors and plugins. MuJoCo also renders and models sensors; Gazebo supports headless learning. Performance and integration effort depend on setup.

Both support robotics and learning; workflows differ.

- https://mujoco.readthedocs.io/en/stable/overview.html
- https://gazebosim.org/docs/harmonic/architecture/
- https://gazebosim.org/libs/sensors/

### 6. GPU compatibility: three jobs

Drawing, fitting a policy, and advancing physics are separate. Timing: 1.5 minutes. Visual: gpu.

Separate rendering, policy training and physics stepping. Standard MuJoCo C-engine stepping uses CPU execution. MJX/JAX and Warp implementations support accelerator-oriented simulation, with hardware/feature differences. Drawing or fitting a network on a GPU does not move physics there automatically. Parallel batches can help; a tiny single environment need not get faster. This demo uses no GPU training or accelerator backend.

Our demo uses CPU physics and NumPy fitting.

- https://mujoco.readthedocs.io/en/stable/overview.html
- https://mujoco.readthedocs.io/en/stable/mjx.html
- Local: demo/task.py, expert.py, learning.py, demo.py, robot.xml, test_demo.py, README.md and comparison.png. Demo files unchanged; saved results are historical.

### 7. Part 2 · Imitation learning

From copying actions to objectives and distributions. Timing: 0 minutes. Visual: divider.

Untimed divider. Follow the lecture sections: motivation/setup, BC, interactive IL, IRL and adversarial IL. Distinguish those five sections from the three matching objectives in the professor's graph. MuJoCo provides transitions; demonstrations provide guidance about desired behavior.

- Ronen I. Brafman, Lecture 13: Imitation Learning (13-ImitationLearning.pdf), 34 slides; supplied PDF reviewed.

### 8. Why learn from demonstrations?

Often it is easier to show a behavior than write its reward. Timing: 1.5 minutes. Visual: setup.

Lecture slides 4-5 assume an MDP (S,A,Tr,R,γ), an expert π_E and demonstrations; the learner never observes R. Data can be trajectories or aligned state-action pairs. Learn π_θ to match behavior and ideally performance. Motivate difficult reward design, costly hardware trials and initializing later RL. Experts may be people, controllers or planners, without being globally optimal. The demo expert is a feedback controller.

Resources: demonstrations · expert queries · environment interaction

- Lecture 13, slides 4-8: motivation, MDP/expert setup, matching objectives and resources.
- Local: demo/task.py, expert.py, learning.py, demo.py, robot.xml, test_demo.py, README.md and comparison.png. Demo files unchanged; saved results are historical.

### 9. Three IL Threads

The professor's roadmap: action, distribution, and reward matching. Timing: 1.5 minutes. Visual: threads.

Show the actual graph from Lecture 13 slide 7. Preserve its labels, groupings, arrows and annotations. Trace BC/action matching; DAgger adds corrective action labels at learner-visited states. GAIL matches visitation; IRL and MaxEnt infer rewards. Three matching objectives differ from the five-section lecture order. This original figure is an intentional image exception to editable diagrams. Visible attribution and assets/three_il_threads_source.json document the source.

- Ronen I. Brafman, Lecture 13: Imitation Learning (13-ImitationLearning.pdf), 34 slides; supplied PDF reviewed.
- Lecture 13, slide 7: Three IL Threads. Original PDF figure; extraction provenance: assets/three_il_threads_source.json.

### 10. Behavior cloning: supervised learning

Predict expert actions from recorded state–action pairs. Timing: 2 minutes. Visual: bc_objective.

Lecture slide 10 minimizes average supervised loss over expert pairs. Use −log π_θ(a|s) for likelihood/cross-entropy and squared error for a deterministic continuous predictor μ_θ(s). Gaussian NLL is another continuous-action loss. Explain symbols without deriving optimization. The demo uses affine regression and NumPy least squares. Offline describes fitting on an existing dataset; collecting data and evaluating deployment still require rollouts.

Offline fitting uses labels; it needs no reward or new rollouts.

- Lecture 13, slides 10-16: BC objective, strengths, covariate shift, quadratic bound, multimodality, causal confusion and improvements.
- Local: demo/task.py, expert.py, learning.py, demo.py, robot.xml, test_demo.py, README.md and comparison.png. Demo files unchanged; saved results are historical.

### 11. Covariate shift compounds errors

An action mistake changes the next inputs the learner receives. Timing: 2 minutes. Visual: drift_bound.

Lecture slides 12-13: learner and expert state distributions can differ. A mistake can affect the remaining horizon. In the finite-horizon classification/cost analysis, ε is disagreement probability on expert states, T is the horizon and per-step excess cost is bounded. Summing remaining costs gives εT(T+1)/2=O(εT²), a worst-case bound also capped by bounded total cost. This is not a conversion from continuous-action MSE to failure probability. The path sketch is conceptual; our favorable linear demo is not designed to drift.

Low expert-data action error does not guarantee rollout success.

- Lecture 13, slides 10-16: BC objective, strengths, covariate shift, quadratic bound, multimodality, causal confusion and improvements.
- https://proceedings.mlr.press/v15/ross11a.html
- Local: demo/task.py, expert.py, learning.py, demo.py, robot.xml, test_demo.py, README.md and comparison.png. Demo files unchanged; saved results are historical.

### 12. Multimodal experts: averages can fail

Left and right can both work; their mean can hit an obstacle. Timing: 1.5 minutes. Visual: multimodal.

Lecture slide 14: the expert can go either side of an obstacle. Squared-error prediction of one action may regress to the conditional mean, straight into the obstacle. A single Gaussian cannot represent separated modes well. A genuinely multimodal conditional distribution, such as a mixture, can represent alternatives. Consistency over a trajectory may also require history or latent intent. This failure mode is absent from our deterministic controller demo.

Represent multiple action modes and choose a coherent behavior.

- Lecture 13, slides 10-16: BC objective, strengths, covariate shift, quadratic bound, multimodality, causal confusion and improvements.

### 13. Causal confusion

A predictive shortcut may be an effect of the expert's action. Timing: 1.5 minutes. Visual: causal.

Lecture slide 15: a pedestrian causes the expert to brake; braking lights the dashboard indicator. The indicator predicts braking in expert data but is an effect of the action. A learner waiting for that indicator may never initiate braking. Recent images of slowing motion can leak similar action consequences. More observation features can therefore hurt. Ask which signal should cause the decision. Closed-loop tests may reveal failures hidden by held-out expert-data loss.

Expert-data validation can look good while the policy fails.

- Lecture 13, slides 10-16: BC objective, strengths, covariate shift, quadratic bound, multimodality, causal confusion and improvements.

### 14. When BC works—and how to help

A strong baseline when the learner stays near expert states. Timing: 1 minutes. Visual: bc_practical.

Lecture slides 11 and 16: BC is simple, scalable and offline; it works well with short horizons, limited shift and stabilizing feedback. Improvements include label-preserving observation augmentation, ensembles/uncertainty signals, conservative fallbacks and expert recovery demonstrations. These mitigate rather than universally solve shift. Separate held-out action loss from closed-loop success. The affine learner can represent our expert over the sampled range.

Our simple, stabilizing expert is a favorable BC example.

- Lecture 13, slides 10-16: BC objective, strengths, covariate shift, quadratic bound, multimodality, causal confusion and improvements.
- Local: demo/task.py, expert.py, learning.py, demo.py, robot.xml, test_demo.py, README.md and comparison.png. Demo files unchanged; saved results are historical.

### 15. DAgger: label learner-visited states

Use the feedback loop from lecture slide 19. Timing: 2 minutes. Visual: dagger.

DAgger means Dataset Aggregation. Initialize by BC, roll out the learner or an expert/learner mixture, query expert actions at visited states, aggregate pairs and retrain on all data. Labels need not equal the actions executed during collection. Lecture slide 20 mixes π_i=β_iπ_E+(1−β_i)π̂_i, decreasing β_i toward zero. This provides corrective labels near learner mistakes. The current demo implements BC, not DAgger.

Aggregate new expert labels with all earlier data.

- Lecture 13, slides 18-22: interactive IL, DAgger diagram/pseudocode, conditional guarantee and expert costs.
- https://proceedings.mlr.press/v15/ross11a.html

### 16. DAgger: from quadratic to linear

Train on distributions induced during learning. Timing: 1.5 minutes. Visual: dagger_bound.

Lecture slide 21 informally states J(π̂)≤J(π_E)+uTε_N+O(1). J is total cost; u bounds action-error cost-to-go increase; ε_N is the best fixed policy's average surrogate loss on collected distributions. The expression suppresses regret, mixing and finite-sample terms. Appropriate no-regret learning and reduction assumptions are needed: Follow-the-Leader is not unconditionally no-regret. The guarantee is for a suitable/best iterate, not automatically the last one. Linear horizon dependence assumes u is controlled independently of T. ε and ε_N use different distributions. Finite data does not guarantee complete state coverage.

A conditional guarantee for a suitable policy iterate.

- Lecture 13, slides 18-22: interactive IL, DAgger diagram/pseudocode, conditional guarantee and expert costs.
- https://proceedings.mlr.press/v15/ross11a.html

### 17. The price: an interactive expert

Label situations the learner actually reaches. Timing: 1.5 minutes. Visual: dagger_cost.

Lecture slide 22: interactive experts must be available and labels can be costly or hard to provide in unfamiliar recovery situations. Learner rollouts can be unsafe on hardware. Human interventions, correction requests and selective uncertainty-based queries can reduce burden. Simulation helps repeated trials without proving hardware safety. DAgger uses expert action labels, whereas GAIL uses discriminator feedback.

Expert guidance during training; independent final deployment.

- Lecture 13, slides 18-22: interactive IL, DAgger diagram/pseudocode, conditional guarantee and expert costs.
- https://proceedings.mlr.press/v15/ross11a.html

### 18. IRL: infer the objective

What reward could explain the expert's behavior? Timing: 1.5 minutes. Visual: irl_why.

Lecture slide 25 contrasts RL: reward → behavior with IRL: demonstrations → reward explanation. Then obtain a policy with planning or RL. Rewards can express intent compactly and may transfer to changed dynamics or robots if features/task meaning remain valid. Transfer is not automatic. Behavior need not uniquely reveal true intent. Candidate reward evaluation typically needs repeated planning/RL, making IRL an outer loop around a control problem.

Infer a reward explanation, then plan or learn a policy.

- Lecture 13, slides 25-30: IRL motivation, reward ambiguity, MaxEnt constraints and reward interpretation.
- https://ai.stanford.edu/~ang/papers/icml00-irl.pdf

### 19. One behavior, many possible rewards

Demonstrations do not identify a unique reward. Timing: 1.5 minutes. Visual: irl_ambiguity.

Lecture slide 26: zero reward makes all policies optimal; positive reward scaling preserves optimal policies. Potential shaping adds γΨ(s′)−Ψ(s) under standard discounted/boundary conditions. Finite-horizon terminal potentials must be handled correctly. Use Ψ for this potential to avoid confusing it with trajectory feature totals Φ. Max-margin and MaxEnt add selection principles. MaxEnt chooses a least-committed feature-matching behavior distribution; it does not uniquely recover the true reward.

IRL needs a selection principle or additional assumptions.

- Lecture 13, slides 25-30: IRL motivation, reward ambiguity, MaxEnt constraints and reward interpretation.
- https://ai.stanford.edu/~ang/papers/icml00-irl.pdf

### 20. MaxEnt IRL: data and notation

Summarize demonstrated behavior using chosen features. Timing: 1 minutes. Visual: maxent_features.

Follow professor slide 27 in order. Given: D contains N expert trajectories; each τ is a sequence of states and actions. Choose a feature vector φ(s,a), a few descriptive numbers such as distance to the nearest obstacle and speed. These features are specified before inferring their reward weights. Capital Φ(τ) adds the feature vectors along one trajectory, with discount γ; μ̂_E averages those totals over the N expert demonstrations. Distinguish these three quantities explicitly: one state-action description, one trajectory total, and the expert-data average. The unknown is a distribution p(τ) over feasible trajectories, not the demonstrated trajectories themselves. We want its expected feature totals to equal μ̂_E. As in the professor's setup, assume deterministic dynamics, so a distribution over feasible trajectories describes behavior. Many distributions can match the same totals; the next slide chooses among them.

Find p(τ): probabilities of feasible trajectories.

- Lecture 13, slide 27: expert trajectories, chosen features, discounted feature totals and expert average.

### 21. MaxEnt IRL: the optimization problem

Many distributions match the expert. Choose the one with most entropy. Timing: 1 minutes. Visual: maxent_problem.

Follow professor slide 28. Optimize over the trajectory probabilities p(τ). The objective is to maximize Shannon entropy H(p)=−Στ p(τ)log p(τ). Explain the two groups of constraints: feature matching E_p[Φ(τ)]=μ̂_E reproduces the expert's average feature totals; Στ p(τ)=1 and p(τ)≥0 make p a valid probability distribution over feasible trajectories. Entropy chooses the least committed distribution among those consistent with the demonstrations. Use the professor's intuition: start with uniform preferences over feasible trajectories and favor some over others only as required to match expert feature totals. This slide defines the problem, not its solution. Do not write a Lagrangian or differentiate any expression.

Assume deterministic dynamics, as in the professor's setup.

- Lecture 13, slide 28: maximize trajectory entropy subject to feature matching and valid probabilities.

### 22. MaxEnt IRL: from solution to reward

Solved using Lagrange multipliers; derivation omitted. Timing: 1 minutes. Visual: maxent_reward.

Use professor slides 29-30 only to state the solution method and result. Say: this constrained optimization is solved using Lagrange multipliers; we omit the derivation. The multipliers w for the feature constraints give p_w(τ)=exp(wᵀΦ(τ))/Z(w), with Z(w)=Στ′exp(wᵀΦ(τ′)) ensuring probabilities sum to one. The weights quantify how strongly each feature must be favored or penalized to match the expert. Define the inferred reward R_w(s,a)=wᵀφ(s,a). Because Φ sums discounted features, wᵀΦ(τ) equals the discounted return under R_w. Thus trajectories have probability proportional to the exponential of their return: higher-return trajectories are more likely, not mandatory. The feature-constraint multipliers are interpretable as reward weights and need not be unique. Do not display the Lagrangian, derivatives or multiplier-solving steps.

Higher-return trajectories are more likely, not mandatory.

- Lecture 13, slides 29-30: solved using Lagrange multipliers; resulting distribution and reward interpretation. Derivation omitted.

### 23. GAIL: match where and how you act

Match expert state–action occupancy. Timing: 1 minutes. Visual: occupancy.

Lecture slide 32: ρ_π(s,a)=Σ from t=0 to ∞ γ^tPr(s_t=s,a_t=a|π), the discounted expected visit count. For γ<1, d_π=(1−γ)ρ_π is normalized. Continuous spaces use measures/densities and integrals. In the same MDP, equal occupancies give equal expected return for any bounded state-action reward. GAIL approximates matching from samples; it does not prove exact equality. Contrast BC action labels and MaxEnt selected feature totals.

Same occupancy ⇒ same expected return for any reward in this MDP.

- Lecture 13, slides 32-34: occupancy measures, adversarial objective and policy training.
- https://arxiv.org/abs/1606.03476

### 24. GAIL: two learners, two objectives

Train one model while keeping the other fixed. Timing: 1 minutes. Visual: gail_learners.

Use professor slide 33 to introduce the two trained models before the full objective. The discriminator D receives expert and current-learner state-action pairs. Expert data has label 1 and learner data has label 0; D predicts expert probability. During discriminator training, update D and keep the policy fixed. The policy π produces actions and new learner rollouts; it learns to receive higher rewards for expert-like behavior. During policy improvement, keep D fixed and update π using RL. The policy also receives an entropy bonus, encouraging stochasticity and exploration. Explain entropy in words only; do not add a separate entropy-definition equation or numerical example. The expert provides stored demonstrations and is not a third model being trained. Alternate these updates. Leave the full minimax objective and workflow for slide 25.

Alternate discriminator training and policy improvement.

- Lecture 13, slides 32-34: occupancy measures, adversarial objective and policy training.
- https://arxiv.org/abs/1606.03476

### 25. GAIL: objective and training workflow

Discriminate expert behavior, then improve the policy. Timing: 2 minutes. Visual: gail_objective_workflow.

Follow professor slides 33-34. Show the full objective plainly: min over π and max over D of the expert expectation of log D plus the learner expectation of log(1−D), minus λH(π). Both expectations use state-action pairs: d_πE is the expert distribution and d_π the learner distribution, with normalized discounted d_π=(1−γ)ρ_π as introduced in the occupancy discussion. D maximizes the classification terms with π fixed. With D fixed, the expert term is constant with respect to π; minimizing the learner term corresponds to maximizing the learned RL reward r_D(s,a)=−log(1−D(s,a)). The policy additionally receives the entropy bonus: λ controls its strength, and minimizing −λH(π) encourages higher policy entropy and exploration. Explain H verbally without displaying a separate formula. Do not use color-coded objective terms, term annotations, or numerical examples. Walk through the compact workflow: collect current-learner rollouts; train D using those pairs plus stored expert demonstrations, with π fixed; improve π using reward plus entropy, with D fixed; repeat with fresh learner rollouts. Omit a separate environment box. Expert labels are not queried online as in DAgger. GAIL learns a policy rather than a fixed transferable task reward.

- Lecture 13, slides 32-34: occupancy measures, adversarial objective and policy training.
- https://arxiv.org/abs/1606.03476

### 26. Compare the learning resources

Available feedback often determines which method is feasible. Timing: 1 minutes. Visual: method_table.

Lecture slide 8 motivates the one-minute resource comparison. BC learns a policy from stored labels, with no interaction/queries needed for fitting. DAgger learns a policy using expert queries and rollouts; initial demos are optional in general although our explanation uses them. IRL/MaxEnt infers reward, then obtains a policy with a model/planner or rollouts. GAIL learns policy via discriminator and many rollouts, without additional expert action queries. Demonstrations are assumed already available; all methods can use rollout evaluation. Ask which method fits a fixed dataset and no simulator.

Copy actions · add corrections · infer intent · match visitation

- Lecture 13, slides 4-8: motivation, MDP/expert setup, matching objectives and resources.
- Lecture 13, slides 18-22: interactive IL, DAgger diagram/pseudocode, conditional guarantee and expert costs.
- Lecture 13, slides 25-30: IRL motivation, reward ambiguity, MaxEnt constraints and reward interpretation.
- Lecture 13, slides 32-34: occupancy measures, adversarial objective and policy training.

### 27. Demo: meet the expert

A two-axis moving body learns to reach a target. Timing: 2 minutes. Visual: demo_task.

First two demo minutes: watch the expert on a seed 42 start, identify body/target, explain observations versus forces. Expert clip(4×error−3×velocity,−10,10) runs at 50 Hz; physics at 100 Hz. Position feedback pulls and velocity feedback brakes. The 1 kg body has two slide joints, fixed height, no gravity or ground-contact motion. The learner gets pairs, not controller gains. Rehearse setup/viewer controls before class and use saved artifacts if unavailable.

Observe error + velocity. Command x/y forces within ±10 N.

- Local: demo/task.py, expert.py, learning.py, demo.py, robot.xml, test_demo.py, README.md and comparison.png. Demo files unchanged; saved results are historical.

### 28. Collect → fit → compare

Fit labels, then test the learner in its own feedback loop. Timing: 6 minutes. Visual: demo_results.

Six remaining demo minutes: two for data/fitting, four for independent learner/comparison. Existing commands collect 100 episodes / 25,000 aligned pairs, train episodes 0–79, validate 80–99 and compare expert/learner/zero on 20 fresh shared seed 42 scenarios. Precompute artifacts for reliable timing. Learner uses current observations and neither queries expert nor replays actions. comparison.png is a saved historical result, not measured by this build: documented expert 20/20, learner 20/20, zero 0/20. Separate action MSE and task success. This favorable affine example does not demonstrate BC failures or implement DAgger/IRL/GAIL. The demo runbook and teaching notes provide arithmetic and success definitions.

- Local: demo/task.py, expert.py, learning.py, demo.py, robot.xml, test_demo.py, README.md and comparison.png. Demo files unchanged; saved results are historical.
- Lecture 13, slides 10-16: BC objective, strengths, covariate shift, quadratic bound, multimodality, causal confusion and improvements.

### 29. Recap: what does each method match?

Simplicity, interaction, robustness, and transfer potential. Timing: 5 minutes. Visual: recap.

Reserve five minutes. Ask why reward design can be hard, why BC can validate well yet fail in rollouts, which labels DAgger adds, why IRL rewards are ambiguous and how GAIL gets its training reward. Revisit action, reward and distribution matching using the lecture graph. Ask why a single Gaussian does not solve separated modes. The demo is favorable BC, not general robustness. HW4 later uses a separate MuJoCo task; add no homework requirements or premature reward-based algorithm derivations.

MuJoCo supplies dynamics. Demonstrations supply guidance.

- Ronen I. Brafman, Lecture 13: Imitation Learning (13-ImitationLearning.pdf), 34 slides; supplied PDF reviewed.
- Local: demo/task.py, expert.py, learning.py, demo.py, robot.xml, test_demo.py, README.md and comparison.png. Demo files unchanged; saved results are historical.

## Validation and preparation

The supplied 34-slide Lecture 13 PDF was read. Slide 9 reuses its original slide-7 graph with image/source checksums. Rebuild, render and reopen 29 visible slides; check no optional/hidden slides, all notes/sources, 29 PDF pages and 5+27+8+5 timing. Within the 27-minute IL part, GAIL has four minutes and the comparison one minute. Verify ten unchanged demo-file hashes. PowerShell checks inspect source/arithmetic; they do not run MuJoCo. Saved demo outcomes are historical. The simulator is not installed in the current Python environment; classroom viewer rehearsal remains separate. See slides/README.md and the current validation reports for checks actually executed.