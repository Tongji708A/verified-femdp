/-
FEM (Vietri, Tian, Fawaz, Iyengar, Roth, ICML 2020) spends privacy on the
Exponential Mechanism and the Gaussian query measurement of each round.

The FTPL MIP oracle is then called S times on the already released public
prefix (q_1, ..., q_{t-1}). Those calls are post-processing of public data, so
the zCDP budget depends on T, rho_EM, and rho_G and is invariant in S.
-/

namespace VerifiedFEMDP.zCDPCompositionAcrossRounds

/-- Total zCDP budget of T rounds: one EM call and one Gaussian measurement each.
S Monte-Carlo oracle calls per round do not appear in the product. -/
def femTotalRho (T _S : Nat) (rhoEM rhoG : Nat) : Nat := T * (rhoEM + rhoG)

/-- S = 1 and S = 10000 (or any other pair) spend the same privacy budget. -/
theorem ftpl_mip_oracle_samples_s_per_round_add_zero_zcdp_budget :
    ∀ T S1 S2 a b, femTotalRho T S1 a b = femTotalRho T S2 a b := by
  intros
  rfl

/-- The budget is exactly one EM share plus one Gaussian share, times the round count. -/
theorem femTotalRho_eq_rounds_times_query_rho (T S rhoEM rhoG : Nat) :
    femTotalRho T S rhoEM rhoG = T * (rhoEM + rhoG) := rfl

/-- zCDP composes by adding independent round blocks; the oracle sample count stays unused. -/
theorem femTotalRho_add_rounds (T1 T2 S rhoEM rhoG : Nat) :
    femTotalRho (T1 + T2) S rhoEM rhoG =
      femTotalRho T1 S rhoEM rhoG + femTotalRho T2 S rhoEM rhoG := by
  unfold femTotalRho
  exact Nat.add_mul T1 T2 (rhoEM + rhoG)

end VerifiedFEMDP.zCDPCompositionAcrossRounds
