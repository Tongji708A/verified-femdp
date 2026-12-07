/-
FEM (Vietri, Tian, Fawaz, Iyengar, Roth, ICML 2020) follows the perturbed leader
with a synthetic sample table. Each of the `T` rounds appends one `d`-bit record,
so the representation uses `O(T · d)` bits.

MWEM keeps an explicit weight for every cell of the binary attribute domain, which
is `2 ^ d` cells. At `d = 64` and `T = 500` that table is more than
`5.7 × 10^14` times larger than FEM's `500 * 64 = 32_000` bits (`4_000` bytes).

Linear attribute perturbation draws one noise coordinate per attribute (`d` draws),
which is strictly smaller than a noise term on every cell of the `2 ^ d` table.
-/

namespace VerifiedFEMDP.FTPLLinearPerturbationOracle

/-- Number of binary attributes in the running example. -/
def binaryAttributeCount : Nat := 64

/-- Number of FTPL rounds in the running example. -/
def roundCount : Nat := 500

/-- MWEM stores one weight per domain cell. -/
def mwemExplicitTableSize (d : Nat) : Nat := 2 ^ d

/-- FEM stores `T` records of `d` bits each. -/
def femSampleBits (T d : Nat) : Nat := T * d

/-- Byte length of the sample table when the bit length is a multiple of 8. -/
def femSampleBytes (T d : Nat) : Nat := femSampleBits T d / 8

/-- Claimed memory-ratio threshold: `5.7 × 10^14`. -/
def trillionFoldThreshold : Nat := 570000000000000

theorem fem_sample_bits_equal_thirty_two_thousand :
    femSampleBits roundCount binaryAttributeCount = 32000 := by
  decide

theorem fem_sample_bytes_equal_four_thousand :
    femSampleBytes roundCount binaryAttributeCount = 4000 := by
  decide

/-- `2 ^ 64` MWEM weights exceed `570000000000000 * (500 * 64)` FEM sample bits. -/
theorem fem_sample_table_saves_over_trillion_fold_memory_at_64_binary_attributes :
    mwemExplicitTableSize binaryAttributeCount >
      trillionFoldThreshold * femSampleBits roundCount binaryAttributeCount := by
  decide

/-- One noise draw per attribute is fewer than one draw per domain cell. -/
theorem linear_attribute_perturbation_uses_d_noise_draws_not_2_pow_d :
    binaryAttributeCount < mwemExplicitTableSize binaryAttributeCount := by
  decide

end VerifiedFEMDP.FTPLLinearPerturbationOracle
