import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.Linarith

namespace VerifiedFEMDP.TwoPlayerZeroSumEquilibriumBound

/-- On the true dataset the self-play error is zero, so the data player's
FTPL payoff is at most data regret alone. -/
lemma game_payoff_bounded_by_data_regret_when_self_error_vanishes :
    ∀ (gamePayoff optZeroErr regData : ℚ),
      gamePayoff ≤ optZeroErr + regData →
      optZeroErr = 0 →
      gamePayoff ≤ regData := by
  intros
  linarith

/-- If the worst-query payoff is at most average-play payoff plus query regret,
and average-play payoff is at most data regret, the worst-query error is at most
the sum of the two regrets. -/
lemma worst_query_error_bounded_when_payoff_bounded_by_data_regret :
    ∀ (maxErr gamePayoff regQuery regData : ℚ),
      maxErr ≤ gamePayoff + regQuery →
      gamePayoff ≤ regData →
      maxErr ≤ regQuery + regData := by
  intros
  linarith

/-- FEM two-player zero-sum minimax: worst-query error is at most the sum of regrets.

The query player's worst-query payoff is at most the average-play payoff plus query regret.
The data player's FTPL payoff is at most the zero self-error of the true dataset plus data regret.
Chaining the two inequalities yields `maxErr ≤ regQuery + regData`. -/
theorem average_play_max_query_error_bounded_by_sum_of_player_regrets :
    ∀ (maxErr gamePayoff regQuery optZeroErr regData : ℚ),
      maxErr ≤ gamePayoff + regQuery →
      gamePayoff ≤ optZeroErr + regData →
      optZeroErr = 0 →
      maxErr ≤ regQuery + regData := by
  intros
  linarith

end VerifiedFEMDP.TwoPlayerZeroSumEquilibriumBound
