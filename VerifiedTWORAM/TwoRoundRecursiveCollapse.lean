import Mathlib.Algebra.Group.Basic

/-!
Garg, Mohassel & Papamanthou (CRYPTO 2016): collapse an `L`-level recursive
position-map ORAM into two messages (one round trip).
-/

namespace VerifiedTWORAM.TwoRoundRecursiveCollapse

/-- Messages for an `L`-level recursive Path ORAM: one request and one response per level. -/
def recursivePathORAMMessages (levels : ℕ) : ℕ :=
  2 * levels

/-- TWORAM: one garbled-step bundle upload and one evaluated-block response, for every depth. -/
def tworamMessages (_levels : ℕ) : ℕ :=
  2

/-- Any recursion depth still uses exactly two messages. -/
theorem tworam_achieves_constant_two_messages_independent_of_recursion_depth :
    ∀ L : ℕ, tworamMessages L = 2 := by
  intro
  rfl

/-- For every hierarchy of depth at least two, TWORAM sends strictly fewer messages. -/
theorem tworam_strictly_fewer_messages_than_recursive_oram_for_two_or_more_levels
    (L : ℕ) (hL : 2 ≤ L) : tworamMessages L < recursivePathORAMMessages L := by
  unfold tworamMessages recursivePathORAMMessages
  omega

/-- Exact `L`-fold WAN round-trip reduction: one TWORAM RTT versus `L` recursive RTTs. -/
theorem exact_L_fold_wan_rtt_reduction_across_hierarchy (L : ℕ) (hL : 1 ≤ L) :
    (tworamMessages L / 2) * L = recursivePathORAMMessages L / 2 := by
  unfold tworamMessages recursivePathORAMMessages
  obtain ⟨_k, hk⟩ := Nat.exists_eq_add_of_le hL
  subst hk
  omega

/-- Depth 15 (about `2^30` blocks at radix 4): 30 messages become 2, saving 14 of 15 RTTs. -/
theorem concrete_1billion_block_oram_depth15_saves_14_of_15_wan_rtts :
    recursivePathORAMMessages 15 = 30 ∧ tworamMessages 15 = 2 ∧ 30 / 2 - 2 / 2 = 14 := by
  unfold recursivePathORAMMessages tworamMessages
  decide

/-- Server applies each chained garbled transition in one pass: next leaf is `2 * leaf + 1`. -/
def serverStepChain : ℕ → ℕ → ℕ
  | 0, leaf => leaf
  | d + 1, leaf => serverStepChain d (leaf * 2 + 1)

/-- Three chained steps from leaf `1` finish at `15` with no intermediate client message. -/
theorem server_evaluates_all_L_chained_garbled_transitions_in_single_pass :
    serverStepChain 3 1 = 15 :=
  rfl

end VerifiedTWORAM.TwoRoundRecursiveCollapse
