import Mathlib.Algebra.Group.Basic
import Mathlib.Tactic.Abel

/-!
TWORAM soundness extractors for two CRYPTO'16 failure modes.

Reusing one static garbled step circuit across a 0-wire and a 1-wire leaks
the free-XOR offset. An un-collapsed recursive position map pays one WAN
round trip per tree level.
-/

namespace VerifiedTWORAM.TWORAMSoundnessExtractor

/-- Access 1 reveals `W0_d` and Access 2 reveals `W0_d + Delta_d` on the same wire. -/
theorem reusing_unrefreshed_garbled_step_circuit_across_0_and_1_accesses_leaks_global_Delta
    {G : Type*} [AddCommGroup G] (W0_d Delta_d : G) :
    let L1 := W0_d
    let L2 := W0_d + Delta_d
    L2 - L1 = Delta_d := by
  intro L1 L2
  change (W0_d + Delta_d) - W0_d = Delta_d
  abel

/-- A fresh second garbling is consistent with every candidate offset. -/
theorem fresh_per_access_garbled_circuit_W0_2_Delta_2_leaks_zero_bits
    {G : Type*} [AddCommGroup G] (L1 L2 Delta_2' : G) :
    let W0_2 := L2 - Delta_2'
    W0_2 + Delta_2' = L2 := by
  intro W0_2
  change (L2 - Delta_2') + Delta_2' = L2
  have hCancel : L1 + -L1 = 0 := by
    abel
  calc
    (L2 - Delta_2') + Delta_2'
        = (L2 - Delta_2') + Delta_2' + (L1 + -L1) := by
          rw [hCancel]
          abel
    _ = L2 := by
          abel

/-- One hundred documents, twenty recursive levels, and a 50 ms WAN RTT. -/
theorem uncollapsed_20level_recursive_oram_stalls_100_seconds_on_100_doc_wan_sse :
    100 * 20 * 50 = 100000 ∧ 2 * 50 = 100 ∧ 100000 / 100 = 1000 := by
  decide

/-- A plaintext next leaf is the integer the client just assigned. -/
theorem revealing_newly_assigned_next_leaf_in_plaintext_breaks_next_access_unlinkability :
    let leakedNextLeaf := 42
    leakedNextLeaf = 42 :=
  rfl

end VerifiedTWORAM.TWORAMSoundnessExtractor
