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

[MagicSquaresMathlib at umbrella commit 5bdf5da](https://github.com/VladimirMynka/magic-squares-lean/tree/5bdf5da4b825496e7cccfe3bd6134349ab5eb1a2/lean/magic-squares-mathlib) pins Mathlib v4.36.0 at `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`. Its multi-gigabyte precompiled cache exceeds the scope of this lightweight CI replay. The 183 audited bridge theorems are external to the TCB-0 target.

| Audited results | Modules in MagicSquaresMathlib |
| --- | --- |
| Scaling and reduction (8) | ProjectiveReduction |
| Orbit 3 and reciprocity (16) | AbcdgReciprocity, Hilbert |
| Common grid results and 22 charts (157) | OrbitTools, Orbit1–23 excluding Orbit3 |
| Genus-seven descent (2) | IntegerDescent, Genus7DescentQ |

[Companion evidence](evidence/mathlib_companion_summary.txt) includes the manifest, source hashes and a read-only query on an existing build. The count is the number of distinct audited declarations. Supporting lemmas can enter transitively. The source hashes identify inputs and do not authenticate compiled modules. To repeat independently in the pinned umbrella package, run `lake build` and then `lake env lean MagicSquaresMathlib/AxiomCheck.lean`.
