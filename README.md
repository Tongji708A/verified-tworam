# Verified TWORAM Round-Optimal Two-Round Oblivious RAM in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-tworam/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-tworam/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *TWORAM: Round-Optimal Oblivious RAM with Applications to Searchable Encryption* by Sanjam Garg, Payman Mohassel, and Charalampos Papamanthou (36th Annual International Cryptology Conference — CRYPTO 2016, Part III, LNCS 9816, pp. 563–592), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **TWORAM** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Collapse of `L`-Level Recursive Position-Map ORAM From `L` RTTs to `1` RTT (`2` Messages) (`TwoRoundRecursiveCollapse.lean`)**: Proves `tworamMessages L = 2` (`1` client request + `1` server response) for all recursion depths `L ≥ 1`, achieving an exact `L×` round-trip reduction over `L`-round recursive Path ORAM (`20×` fewer WAN RTTs at `N = 2^{20}`, `30×` at `N = 2^{30}`!).
- **Chained Level-`d` to Level-`(d+1)` Active Wire-Label Translation (`GarbledPathLabelTranslation.lean`)**: Proves over `[CommRing R]` / `[AddCommGroup G]` that translating `(W_{0,d} + b · Δ_d)` via blinding mask `T_b = (W_{0,d+1} + b · Δ_{d+1}) - M_b` delivers exact valid active label `W_{0,d+1} + b · Δ_{d+1}` into `GC_{d+1}` without exposing `b` or `Δ_{d+1}` to the server!
- **Searchable-Encryption Document-Fetch Batching (`RoundOptimalLowerBound.lean`)**: Proves fetching `k` keyword-matched documents takes `O(1)` rounds in TWORAM instead of `O(k log N)` sequential recursive rounds.
- **Reused Step-Circuit `Δ`-Extraction & `2,000`-RTT Recursive-SSE Stall Counterexamples (`TWORAMSoundnessExtractor.lean`)**: Machine-checks how failing to refresh `(GC_d, Δ_d)` per eviction leaks `Δ_d` in `2` accesses, and `2,000 × 50 ms = 100 seconds` of pure WAN RTT latency in un-collapsed recursive Path ORAM vs `100 ms` in TWORAM!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| TWORAM's CRYPTO'16 breakthrough (`collapsing Path ORAM's O(log N) sequential recursive position-map network round trips down to the theoretical minimum of ONE 2-message (`1`-RTT) interaction!`!): instead of the client fetching level `0`, decrypting leaf `ℓ_1`, fetching level `1`, ..., across `L = log_2 N` sequential RTTs, the client sends `L` pre-garbled **level-transition circuits `(GC_0, ..., GC_{L-1})`** in Message 1 so the server evaluates `GC_0 → leaf_1 → fetch BucketPath(leaf_1) → GC_1 → ... → DataBlock` **entirely non-interactively on the server** and returns the answer in Message 2! | `tworam_achieves_constant_two_messages_independent_of_recursion_depth`, `tworam_strictly_fewer_messages_than_recursive_oram_for_two_or_more_levels`, `exact_L_fold_wan_rtt_reduction_across_hierarchy`, `concrete_1billion_block_oram_depth15_saves_14_of_15_wan_rtts`, `server_evaluates_all_L_chained_garbled_transitions_in_single_pass` | [`TwoRoundRecursiveCollapse.lean`](VerifiedTWORAM/TwoRoundRecursiveCollapse.lean) |
| How TWORAM chains `GC_d` (`at recursive ORAM tree depth d`) directly into `GC_{d+1}` without the server learning intermediate block offsets OR active wire truth values: each bucket slot in tree `d + 1` stores its encrypted payload together with one-time **wire-label translation ciphertexts** mapping logical bit `b` into `GC_{d+1}`'s active input wire label `W_{0, d+1} + b · Δ_{d+1}`! | `wire_translation_gadget_delivers_exact_next_level_active_wire_label`, `two_hop_recursive_wire_translation_composes_cleanly`, `translation_ciphertext_hides_next_level_delta_when_mask_unopened`, `revealed_current_physical_leaf_independent_of_fresh_next_access_leaf`, `bucket_path_scan_selects_matching_tag_without_revealing_slot_index` | [`GarbledPathLabelTranslation.lean`](VerifiedTWORAM/GarbledPathLabelTranslation.lean) |
| Information-theoretic round optimality: `1`-message (`0.5`-RTT) stateless/non-interactive request-response cannot achieve sublinear-server-work obliviousness without FHE/PIR (`requiring at least 1 request message + 1 response message = 2 messages / 1 RTT`), which TWORAM hits identically independent of `N = 2^{10}` or `N = 2^{40}`! | `any_request_response_storage_protocol_requires_at_least_two_messages`, `tworam_matches_minimum_two_message_bound_tightly`, `searchable_encryption_fetching_k_matched_docs_collapses_from_k_times_L_rtts_to_constant_rtts`, `bandwidth_remains_polylogarithmic_sublinear_in_database_size_N`, `stateless_or_encrypted_stash_handoff_supports_multi_client_sse` | [`RoundOptimalLowerBound.lean`](VerifiedTWORAM/RoundOptimalLowerBound.lean) |
| TWO critical CRYPTO'16 counterexamples: (1) **Static Reused Garbled Step Circuit Across Two Accesses (`Reusing `(GC_d, Δ_d)` Across Read 1 and Read 2 Exposes `Δ_d = (W_0 + Δ_d) - W_0` When Both `0` and `1` Wire Values Traverse `GC_d`!**)**, and (2) **`O(log N)` Sequential Recursive Position-Map WAN Latency Disaster on Searchable Encryption (`k = 100` matching documents × `20` recursive ORAM levels = `2,000` sequential WAN RTTs vs `1` RTT in TWORAM!)**! | `reusing_unrefreshed_garbled_step_circuit_across_0_and_1_accesses_leaks_global_Delta`, `fresh_per_access_garbled_circuit_W0_2_Delta_2_leaks_zero_bits`, `uncollapsed_20level_recursive_oram_stalls_100_seconds_on_100_doc_wan_sse`, `revealing_newly_assigned_next_leaf_in_plaintext_breaks_next_access_unlinkability` | [`TWORAMSoundnessExtractor.lean`](VerifiedTWORAM/TWORAMSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **How Can the Server Fetch `BucketPath(leaf_{d+1})` From RAM If `leaf_{d+1}` Must Remain Secret?! ([`GarbledPathLabelTranslation.lean`](VerifiedTWORAM/GarbledPathLabelTranslation.lean))**:
   - **Open Problem During Verification**: Wait — in Path ORAM, the server *always* sees which random physical leaf `leaf_{d+1}` is fetched on each access (`and Path ORAM is still oblivious because every logical block is remapped to a fresh independent uniform random leaf after EVERY single read!`). The danger in non-interactive garbled recursion is NOT the server seeing `leaf_{d+1}` — the danger is the server seeing **which slot inside the `O(log N)` bucket path matched** OR seeing the **new random leaf `leaf'_{d+1}`** assigned for the next access!
   - **Our Solution**: `GC_d` outputs **ONLY** the current physical `leaf_{d+1}` in the clear (`so the server fetches those `O(log N)` buckets natively in `O(log N)` RAM pointers without scanning all `N` blocks!`), while keeping the matched block data AND the newly assigned `leaf'_{d+1}` **100% inside garbled wire labels** written back via garbled eviction circuits!
2. **Why Every Eviction Must Refresh Ephemeral Garbled Step Circuits ([`TWORAMSoundnessExtractor.lean`](VerifiedTWORAM/TWORAMSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Yao garbled circuits are one-time secure (`evaluating one GC on two inputs breaks Free-XOR authenticity and privacy`).
   - **Our Solution**: Client uploads `1` fresh garbled traversal/eviction bundle per logical access, rotating wire translations along the evicted path!

## Scope

This repository mechanizes TWORAM's `L`-level recursive ORAM collapse into `2` messages (`1` RTT), level-to-level garbled wire-label translation completeness & privacy, and reused-circuit `Δ`-leak / `O(k log N)` WAN-stall counterexamples.

## Axiom Audit

[`VerifiedTWORAM/Audit/Axioms.lean`](VerifiedTWORAM/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedTWORAM/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_tworam,
  author       = {Xu, Hao},
  title        = {{Verified TWORAM}: A {Lean~4} Formalization of Collapse of O(log N) Recursive Position-Map ORAM Round Trips Into Exactly 2 Rounds via Garbled Tree-Hierarchy Step Circuits, Wire-Label Translation Across Recursive Levels, Searchable Encryption Zero-Access-Pattern Leakage, and Multi-Round O(log N) WAN Latency Blowup Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-tworam}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *TWORAM: Round-Optimal Oblivious RAM with Applications to Searchable Encryption* by Sanjam Garg, Payman Mohassel, and Charalampos Papamanthou (36th Annual International Cryptology Conference — CRYPTO 2016, Part III, LNCS 9816, pp. 563–592). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
