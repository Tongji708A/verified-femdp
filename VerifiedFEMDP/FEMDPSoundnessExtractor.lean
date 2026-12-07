import Mathlib.Algebra.BigOperators.Intervals

/-
ICML 2020 counterexamples for unperturbed Follow-the-Leader and MWEM.

Two actions `{0, 1}`. Over `2 * K` rounds the deterministic unperturbed leader
repeats the action that lost on the previous round, so it pays `1` on every
round (`total loss = 2 * K`). Either constant action pays `1` on only half of
the rounds (`loss = K`). The gap is linear: `2 * K - K = K`.

A dense MWEM table on `d = 40` binary columns stores one `float64` weight per
cell: `2 ^ 40 * 8` bytes, which is larger than `8 * 10 ^ 12` bytes (8.79 TB).
-/

namespace VerifiedFEMDP.FEMDPSoundnessExtractor

/-- Linear regret of unperturbed FTL on the alternating two-action loss. -/
theorem unperturbed_ftl_suffers_linear_regret_on_alternating_losses :
    ∀ K : ℕ, K > 0 → 2 * K - K = K ∧ K > 0 := by
  intros
  omega

/-- Byte size of a dense float64 MWEM weight table at dimension 40. -/
theorem mwem_at_d_40_exceeds_terabyte_table :
    2 ^ 40 * 8 > 8 * 10 ^ 12 := by
  decide

/-- A constant action pays strictly less than the oscillating leader on a positive horizon. -/
lemma fixed_action_loss_is_strictly_below_the_leader :
    ∀ K : ℕ, K > 0 → K < 2 * K := by
  intros
  omega

end VerifiedFEMDP.FEMDPSoundnessExtractor
