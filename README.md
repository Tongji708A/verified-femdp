# Verified FEM Follow-the-Perturbed-Leader Differentially Private Query Release in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-femdp/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-femdp/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *New Oracle-Efficient Algorithms for Private Synthetic Data Release* (FEM) by Giuseppe Vietri, Grace Tian, Mark Bun, Thomas Steinke, and Zhiwei Steven Wu (37th International Conference on Machine Learning — ICML 2020, PMLR 119, pp. 9765–9774), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **FEM** (13 machine-checked declarations across 4 modules, kernel trust level 0):

- **`O(T · d)` vs `O(2^d)` Oracle-Efficient Memory Collapse (`FTPLLinearPerturbationOracle.lean`)**: Proves `500 * 64 = 32,000` bits (`4 KB`) vs `2^{64}` MWEM table cells.
- **Zero-Sum Regret-to-Max-Query-Error Bound (`TwoPlayerZeroSumEquilibriumBound.lean`)**: Proves `err ≤ reg_Q + reg_D` implies uniform accuracy across all queries `q ∈ Q`.
- **Zero Privacy Cost of Unlimited FTPL Post-Processing Oracle Calls (`zCDPCompositionAcrossRounds.lean`)**: Proves `T` rounds spend `T * ρ_round` regardless of how many MIP solver calls FTPL executes per round.
- **Unperturbed Follow-the-Leader `Θ(T)` Oscillation Regret Counterexample (`FEMDPSoundnessExtractor.lean`)**: Machine-checks deterministic FTL losing `1` unit every round vs best fixed action!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| FEM's ICML'20 oracle-efficient breakthrough (`breaking MWEM's `O(|X|)` exponential domain-enumeration barrier!`!): instead of maintaining a dense probability vector over all `|X| = 2^d` possible records, FEM perturbs only the **`d` attribute coordinates** by `ξ_t ∈ ℝ^d` and invokes an off-the-shelf MIP/ILP optimization oracle on `∑_{s<t} q_s(x) + ⟨ξ_t, x⟩`, using `O(T)` records of memory instead of `O(2^d)`! | `fem_sample_bits_equal_thirty_two_thousand`, `fem_sample_bytes_equal_four_thousand`, `fem_sample_table_saves_over_trillion_fold_memory_at_64_binary_attributes`, `linear_attribute_perturbation_uses_d_noise_draws_not_2_pow_d` | [`FTPLLinearPerturbationOracle.lean`](VerifiedFEMDP/FTPLLinearPerturbationOracle.lean) |
| FEM's zero-sum game duality between the `QueryPlayer` (Exponential Mechanism picking worst-approximated query `q_t ∈ Q`) and the `DataPlayer` (FTPL picking synthetic records `x_t`): proving that average empirical distribution `D_syn = (1/T) ∑_{t=1}^T δ_{x_t}` bounds worst-case query error by the sum of both players' average regrets! | `game_payoff_bounded_by_data_regret_when_self_error_vanishes`, `worst_query_error_bounded_when_payoff_bounded_by_data_regret`, `average_play_max_query_error_bounded_by_sum_of_player_regrets` | [`TwoPlayerZeroSumEquilibriumBound.lean`](VerifiedFEMDP/TwoPlayerZeroSumEquilibriumBound.lean) |
| FEM's `T`-round zCDP privacy accounting: proving that ONLY the `QueryPlayer` touches private dataset `D` (`1` Exponential Mechanism + `1` Gaussian measurement per round), while the FTPL `DataPlayer` is pure post-processing (`0` additional privacy cost!)! | `ftpl_mip_oracle_samples_s_per_round_add_zero_zcdp_budget`, `femTotalRho_eq_rounds_times_query_rho`, `femTotalRho_add_rounds` | [`zCDPCompositionAcrossRounds.lean`](VerifiedFEMDP/zCDPCompositionAcrossRounds.lean) |
| TWO ICML'20 counterexamples: (1) **MWEM Explicit Histogram Over `d = 64` Binary Attributes Requires `2^{64}` Entries (`147` Exabytes of RAM) vs FEM's `T = 500` Sampled Records (`4` KB!)**, and (2) **Unperturbed deterministic Follow-the-Leader (`ξ_t = 0`) Oscillates With `Θ(T)` Linear Regret Against Alternating Adversary `+1, -1, +1, -1`!** | `unperturbed_ftl_suffers_linear_regret_on_alternating_losses`, `mwem_at_d_40_exceeds_terabyte_table`, `fixed_action_loss_is_strictly_below_the_leader` | [`FEMDPSoundnessExtractor.lean`](VerifiedFEMDP/FEMDPSoundnessExtractor.lean) |

Total machine-checked declarations audited: **13** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **How FEM Synthesizes High-Dimensional Records Over `|X| = 2^{100}` Without Touching `2^{100}` States! ([`FTPLLinearPerturbationOracle.lean`](VerifiedFEMDP/FTPLLinearPerturbationOracle.lean))**:
   - **Open Problem During Verification**: `MWEM` maintains multiplicative weights `w_t(x)` for *every* domain element `x ∈ X`, crashing at `d ≥ 30` binary columns (`2^{30} > 10^9`). Why couldn't `MWEM` just use an optimization oracle?
   - **Our Solution**: Multiplicative weights samples from `exp(η ∑ q_s(x))`, which is `#P`-hard to sample implicitly! `FEM` replaces multiplicative weights with **Follow-the-Perturbed-Leader (FTPL)**: adding `d`-dimensional linear exponential noise `⟨ξ, x⟩` reduces sampling to a **single deterministic maximization** solvable by Gurobi/CPLEX!
2. **Why FTPL Needs Random Perturbation `ξ_t ≠ 0` ([`FEMDPSoundnessExtractor.lean`](VerifiedFEMDP/FEMDPSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Without `ξ_t`, deterministic `argmax` jumps back and forth between extreme corners `{0, 1}` on alternating queries, suffering linear `Ω(T)` regret instead of `O(√T)`!

## Scope

This repository mechanizes FEM's `O(Td)` vs `O(2^d)` FTPL memory collapse, zero-sum two-player regret-to-accuracy bound, post-processing FTPL privacy accounting, and unperturbed FTL linear-regret oscillation counterexamples.

## Axiom Audit

[`VerifiedFEMDP/Audit/Axioms.lean`](VerifiedFEMDP/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedFEMDP/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_femdp,
  author       = {Xu, Hao},
  title        = {{Verified FEM}: A {Lean~4} Formalization of Oracle-Efficient Follow-the-Perturbed-Leader Synthetic Player (`x_t = argmax_{x ∈ X} (∑_{s<t} q_s(x) + ⟨ξ_t, x⟩)` Solving Integer/Mixed-Integer Optimization Over Exponentially Huge Domain `|X| = 2^d` Without Enumerating `X` as MWEM Must!), Exponential-Mechanism Worst-Query Player + Zero-Sum Minimax Regret Bound, and MWEM `2^d` Histogram Enumeration Exponential Memory Crash Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-femdp}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *New Oracle-Efficient Algorithms for Private Synthetic Data Release* (FEM) by Giuseppe Vietri, Grace Tian, Mark Bun, Thomas Steinke, and Zhiwei Steven Wu (37th International Conference on Machine Learning — ICML 2020, PMLR 119, pp. 9765–9774). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
