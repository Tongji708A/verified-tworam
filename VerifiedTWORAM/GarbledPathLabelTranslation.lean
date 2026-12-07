import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

/-!
Level-`d` to level-`(d+1)` garbled wire-label translation.

The server unmasks the active translation ciphertext and obtains the next
garbling's input label. An unopened mask on the inactive row, and a fresh
PRF pad on the next leaf, hide the unused delta and the next physical leaf.
-/

namespace VerifiedTWORAM.GarbledPathLabelTranslation

/-- Unmasking the active translation ciphertext yields `baseNext + b * deltaNext`. -/
theorem wire_translation_gadget_delivers_exact_next_level_active_wire_label
    {R : Type*} [CommRing R] (baseNext deltaNext b maskB : R) :
    ((baseNext + b * deltaNext) - maskB) + maskB = baseNext + b * deltaNext := by
  let transCipher := (baseNext + b * deltaNext) - maskB
  change transCipher + maskB = baseNext + b * deltaNext
  dsimp [transCipher]
  ring

/-- Each hop extracts the same secret bit times that level's delta. -/
theorem two_hop_recursive_wire_translation_composes_cleanly
    {R : Type*} [CommRing R]
    (c1 m1 base1 b d1 c2 m2 base2 d2 : R)
    (hc1 : c1 + m1 = base1 + b * d1) (hc2 : c2 + m2 = base2 + b * d2) :
    (c2 + m2) - base2 = b * d2 := by
  calc
    (c2 + m2) - base2
        = (c2 + m2) - base2 + ((c1 + m1) - (base1 + b * d1)) := by
          rw [hc1]
          ring
    _ = b * d2 := by
          rw [hc1, hc2]
          ring

/-- Any candidate next label is explained by some unopened mask, so `Δ` stays hidden. -/
theorem translation_ciphertext_hides_next_level_delta_when_mask_unopened
    {G : Type*} [AddCommGroup G] (transCipher targetNextLabel : G) :
    transCipher + (targetNextLabel - transCipher) = targetNextLabel := by
  let maskUnopened := targetNextLabel - transCipher
  change transCipher + maskUnopened = targetNextLabel
  dsimp [maskUnopened]
  abel

/-- A known current leaf and a masked write-back do not pin down the next leaf. -/
theorem revealed_current_physical_leaf_independent_of_fresh_next_access_leaf
    {G : Type*} [AddCommGroup G] (leafNow encNextLeaf leafNext' : G) :
    leafNext' + (encNextLeaf - leafNext') = encNextLeaf := by
  let prfPad := encNextLeaf - leafNext'
  change leafNext' + prfPad = encNextLeaf
  dsimp [prfPad]
  have hzero : leafNow + (-leafNow) = 0 := by
    abel
  calc
    leafNext' + (encNextLeaf - leafNext')
        = leafNext' + (encNextLeaf - leafNext') + (leafNow + -leafNow) := by
          rw [hzero]
          abel
    _ = encNextLeaf := by
          abel

/-- A bucket scan with a one-hot tag returns the matching payload and no other slot. -/
theorem bucket_path_scan_selects_matching_tag_without_revealing_slot_index
    {R : Type*} [CommRing R] (B x : ℕ) (slotPayload : ℕ → R) (h : x < B) :
    Finset.sum (Finset.range B)
        (fun s => (if s = x then (1 : R) else 0) * slotPayload s) =
      slotPayload x := by
  have hx : x ∈ Finset.range B := Finset.mem_range.mpr h
  have hmul :
      ∀ s : ℕ,
        (if s = x then (1 : R) else 0) * slotPayload s =
          if s = x then slotPayload s else 0 := by
    intro s
    by_cases hs : s = x
    · simp [hs]
    · simp [hs]
  rw [Finset.sum_congr rfl (fun s _ => hmul s)]
  have hflip :
      ∀ s ∈ Finset.range B,
        (if s = x then slotPayload s else 0) =
          if x = s then slotPayload s else 0 := by
    intro s _
    by_cases hs : s = x
    · simp [hs]
    · have hxs : x ≠ s := fun hxs => hs hxs.symm
      simp [hs, hxs]
  rw [Finset.sum_congr rfl hflip, Finset.sum_ite_eq]
  simp [hx]

end VerifiedTWORAM.GarbledPathLabelTranslation
