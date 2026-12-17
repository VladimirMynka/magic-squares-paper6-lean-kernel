# Lean certificates for magic square surfaces · Paper 6

[![Verify Lean 4.36.0 Kernel & Evidence](https://github.com/VladimirMynka/magic-squares-paper6-lean-kernel/actions/workflows/verify.yml/badge.svg)](https://github.com/VladimirMynka/magic-squares-paper6-lean-kernel/actions/workflows/verify.yml)

[Vladimir Mynka](https://orcid.org/0009-0007-0538-3716) · [aiXiv:2612.04761](https://aixiv.online/abs/2612.04761) · [Interactive workbench](https://magic-squares.mynka.tech/en/lean)

## Scope of verification

The certXiv TCB-0 GitHub Actions target is **DeepKernelCert only**. The project uses stock Lean 4.36.0 with no Mathlib dependency. Its 62 build inputs are the root module, 58 submodules and three configuration files. The audit covers 122 theorems. Kernel replay checks the declared propositions. The geometric interpretation of the records, the decoding of packed arithmetic and the completeness of external searches remain separate obligations in the paper.

| Theorems | Main modules in DeepKernelCert | Optional helpers in tools/ (.cjs) |
| --- | --- | --- |
| Character calculation (20) | PostedMinor, Annihilator, OrbitChecks, ConicRecords, DirectoryChecks, LineChecks, PicardRank426 | records, equations |
| Braids (26) | Isolation, SignedChecks, FreeBraidChecks | planes |
| Meridians (17) | Meridian modules for 12 masks, BinaryChecks, MeridianReduction | meridian, meridian-summary |
| Lattices (53) | RawPart0–3, DualChecks, Hermite, HermiteSmall, GramChecks, CohomologyChecks, Cohomology511, IntegralNS12Masks | lattice, raw, action, hermite, checks, summary |
| Curve obstructions (6) | UnrestrictedMod125, Genus0Mod5Exhaustion | none |

Lake uses the committed inputs directly. Regeneration can require external data and scripts from Paper 3. The helper syntax checks in the receipt do not exercise regeneration.

## How to trace the rank certificate

1. [MeridianOps](lean/deep-kernel-cert/DeepKernelCert/MeridianOps.lean) interprets the four lists of a relation as edges, signed columns, exceptional addresses and selected sheets. The divisibility check covers every sheet. Only the rank witness uses the selection.
2. [FullOps](lean/deep-kernel-cert/DeepKernelCert/FullOps.lean) compares the full list of compacted rows to `selected511`. The theorem `reduction511` in [Meridian511](lean/deep-kernel-cert/DeepKernelCert/Meridian511.lean) proves this equality as part of `test511`. The low 2,304 bits label both orientations of each edge. The next 426 are quotient bits in column order. Each compacting pass moves the upper group of s bits down by 15s, joining two groups in the low 2s bits of a 32s-bit period.
3. [BinaryOps](lean/deep-kernel-cert/DeepKernelCert/BinaryOps.lean) takes 441 transformation bits from each source column. Copies at stride 2,729 cannot overlap. The mask at bit 2,730j picks bit j of copy j. Source words fit 2,730 bits, so multiplication keeps them disjoint and XOR adds them over the binary field. [BinaryChecks](lean/deep-kernel-cert/DeepKernelCert/BinaryChecks.lean) proves the three stripes and the distinct leading positions. [MeridianReduction](lean/deep-kernel-cert/DeepKernelCert/MeridianReduction.lean) joins those results with the input equality. The independent rows reach the full dimension 897 + 426.
4. [IntegralNS12Masks](lean/deep-kernel-cert/DeepKernelCert/IntegralNS12Masks.lean) combines the hypotheses used in decoding the action. In particular `dualCheck` supplies the offset and sparse-row bounds for `timesH`. Its three simultaneous blocks use at most 512 products of two residues at most 255 per lane. The second elimination in [Cohomology](lean/deep-kernel-cert/DeepKernelCert/Cohomology.lean) can stop at the rational rank because each nonzero Smith factor contributes at most one pivot to the halved even image. The manuscript gives the rank argument and the permutation relating the two coordinate orders.

## Local replay

From the checkout root, use Bash with Lean 4.36.0 installed. Allow tens of minutes for a single-threaded build. Each checker invocation replays all 59 modules.

```bash
set -eu
sha256sum -c evidence/SHA256SUMS
cd lean/deep-kernel-cert
ulimit -s 8192
export LEAN_NUM_THREADS=1 LC_ALL=C
lake build
modules=$(printf '%s\n' DeepKernelCert/*.lean | sed 's@/@.@;s/\.lean$//')
for pass in 1 2 3; do
  lake env leanchecker $modules DeepKernelCert
done
lake env lean DeepKernelCert/AxiomCheck.lean > .lake/audit.txt
cmp .lake/audit.txt ../../evidence/axiom_report.txt
```

[Replay transcript](evidence/replay_receipt.txt) records local elapsed seconds and Linux maximum child RSS in KiB for each command. RSS is a high-water mark for a process, not the sum of simultaneous allocations. [Kernel audit](evidence/axiom_report.txt) lists the dependencies of each declaration. The standard logical dependencies are limited to `propext`, `Quot.sound` and `Classical.choice`.

## External Mathlib bridge

[MagicSquaresMathlib at umbrella commit 5bdf5da](https://github.com/VladimirMynka/magic-squares-lean/tree/5bdf5da4b825496e7cccfe3bd6134349ab5eb1a2/lean/magic-squares-mathlib) pins Mathlib v4.36.0 at `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`. The 183 audited bridge theorems are external to the `certxiv.json` TCB-0 target, and are independently verified by the parallel `verify-mathlib` job in [`.github/workflows/verify.yml`](.github/workflows/verify.yml) (which checks out the pinned umbrella commit, verifies the source tree SHA-256 digest `ee2754d1a8cccabf3800ee22101f4d4edfce189f5ec7f83a8784b8f18480926d`, fetches the Mathlib v4.36.0 cache with `lake exe cache get`, runs `lake build`, and diffs all 183 outputs of `MagicSquaresMathlib/AxiomCheck.lean` byte-for-byte against [`evidence/mathlib_axiom_report.txt`](evidence/mathlib_axiom_report.txt)).

| Audited results | Modules in MagicSquaresMathlib |
| --- | --- |
| Scaling and reduction (8) | ProjectiveReduction |
| Orbit 3 and reciprocity (16) | AbcdgReciprocity, Hilbert |
| Common grid results and 22 charts (157) | OrbitTools, Orbit1–23 excluding Orbit3 |
| Genus-seven descent (2) | IntegerDescent, Genus7DescentQ |

[Companion evidence](evidence/mathlib_companion_summary.txt) includes the manifest, source hashes and a read-only query on an existing build; [Mathlib axiom report](evidence/mathlib_axiom_report.txt) stores the exact 183-line stdout of `MagicSquaresMathlib/AxiomCheck.lean` checked in CI. The count is the number of distinct audited declarations. Supporting lemmas can enter transitively. To repeat independently in the pinned umbrella package, run `lake exe cache get && lake build && lake env lean MagicSquaresMathlib/AxiomCheck.lean`.

## Six-paper declaration inventory

The pins below identify the published TCB-0 jobs. Paper 6 uses its v1 baseline. Only the focused column is covered by the corresponding pure replay.

| Paper | certXiv | aiXiv | Focused repository and verified commit | Focused | Archive only | Mathlib |
|---|---|---|---|---:|---:|---:|
| 1 | [certxiv:2612.00111v3](https://certxiv.org/abs/certxiv:2612.00111v3) | [aiXiv:2612.04755](https://aixiv.online/abs/2612.04755) | [magic-squares-paper1-five-of-nine](https://github.com/VladimirMynka/magic-squares-paper1-five-of-nine) [`ced61d5d160b060e83e8d772420673715658e87f`](https://github.com/VladimirMynka/magic-squares-paper1-five-of-nine/tree/ced61d5d160b060e83e8d772420673715658e87f) | 243 | 0 | 0 |
| 2 | [certxiv:2612.00113v2](https://certxiv.org/abs/certxiv:2612.00113v2) | [aiXiv:2612.04756](https://aixiv.online/abs/2612.04756) | [magic-squares-paper2-six-of-nine](https://github.com/VladimirMynka/magic-squares-paper2-six-of-nine) [`61457b483a4ad3998a25b05d1abcc0dc17ec9346`](https://github.com/VladimirMynka/magic-squares-paper2-six-of-nine/tree/61457b483a4ad3998a25b05d1abcc0dc17ec9346) | 263 | 0 | 0 |
| 3 | [certxiv:2612.00114v3](https://certxiv.org/abs/certxiv:2612.00114v3) | [aiXiv:2612.04758](https://aixiv.online/abs/2612.04758) | [magic-squares-paper3-picard-brauer](https://github.com/VladimirMynka/magic-squares-paper3-picard-brauer) [`7a743dfc17e957a7da399b8113ba7543fcd68bda`](https://github.com/VladimirMynka/magic-squares-paper3-picard-brauer/tree/7a743dfc17e957a7da399b8113ba7543fcd68bda) | 433 | 0 | 0 |
| 4 | [certxiv:2612.00123v1](https://certxiv.org/abs/certxiv:2612.00123v1) | [aiXiv:2612.04759](https://aixiv.online/abs/2612.04759) | [magic-squares-paper4-low-genus](https://github.com/VladimirMynka/magic-squares-paper4-low-genus) [`2511689e22b0996843c9128f9fc0281188184984`](https://github.com/VladimirMynka/magic-squares-paper4-low-genus/tree/2511689e22b0996843c9128f9fc0281188184984) | 249 | 0 | 0 |
| 5 | [certxiv:2612.00124v1](https://certxiv.org/abs/certxiv:2612.00124v1) | [aiXiv:2612.04760](https://aixiv.online/abs/2612.04760) | [magic-squares-paper5-hyperbolicity](https://github.com/VladimirMynka/magic-squares-paper5-hyperbolicity) [`813f2383cfdc309942a3037e3f4dc42d5ff2dc78`](https://github.com/VladimirMynka/magic-squares-paper5-hyperbolicity/tree/813f2383cfdc309942a3037e3f4dc42d5ff2dc78) | 237 | 310 | 0 |
| 6 | [certxiv:2612.00125v1](https://certxiv.org/abs/certxiv:2612.00125v1) | [aiXiv:2612.04761](https://aixiv.online/abs/2612.04761) | [magic-squares-paper6-lean-kernel](https://github.com/VladimirMynka/magic-squares-paper6-lean-kernel) [`636526cbf340b8104e61daf9be7c1074d93ccd7a`](https://github.com/VladimirMynka/magic-squares-paper6-lean-kernel/tree/636526cbf340b8104e61daf9be7c1074d93ccd7a) | 122 | 0 | 183 |

The 1,547 focused entries include 237 in Paper 5. The 183 Mathlib names belong to the separate companion audit. Adding 310 archive-only names gives 2,040.

At the Paper 5 pin, `evidence/archive.txt` (SHA-256 `688f4b1cf4ff3d49844de2f6e1f2d6184918f0723eccc068d5198e411fbd8c5f`) records 374 Wave4L names. The intersection with `evidence/axiom_report.txt` consists of the 64 core names from `lean/hyperbolicity-jets-cert/Certificates/Wave4_L_Core.lean`. The remaining 310 have 10 axiom-free, 200 propext-only and 100 three-standard-axiom entries. Their report rows in archive order have SHA-256 `03f6f49585637483a07d671870fcf4439fe716f712ece70fde305ce9e41bd374`.

The complete source is [lean/open-problems/OpenProblems/Wave4_L_Hyperbolicity.lean](https://github.com/VladimirMynka/magic-squares-lean/blob/5bdf5da4b825496e7cccfe3bd6134349ab5eb1a2/lean/open-problems/OpenProblems/Wave4_L_Hyperbolicity.lean) (SHA-256 `235ba534e7eac12eb141a45d2659a19d81a8fc0eddb4ee83313abd5f1820b892`). The 310 are outside both focused replays for Papers 5 and 6.

[Declaration counts and hashes](evidence/series_inventory_provenance.txt) give the report comparison command. [Lifting and search](evidence/lifting_and_search_spec.txt) specifies the finite domains. [Bridge excerpts](evidence/mathlib_bridge_excerpts.txt) include the integer proof and the independent CI record. The root manifest also covers `evidence/SHA256SUMS`, the manifest used by CI. Run `sha256sum -c SHA256SUMS` at the repository root.
