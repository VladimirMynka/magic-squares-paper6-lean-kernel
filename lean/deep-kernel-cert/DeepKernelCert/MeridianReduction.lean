import DeepKernelCert.Meridian511
import DeepKernelCert.Meridian495
import DeepKernelCert.Meridian383
import DeepKernelCert.Meridian510
import DeepKernelCert.Meridian382
import DeepKernelCert.Meridian351
import DeepKernelCert.Meridian367
import DeepKernelCert.Meridian319
import DeepKernelCert.Meridian381
import DeepKernelCert.Meridian506
import DeepKernelCert.Meridian494
import DeepKernelCert.Meridian254
import DeepKernelCert.BinaryChecks

namespace DeepKernelCert.Meridian
set_option maxHeartbeats 0

-- Three consecutive sets of 441 rows certify every row of S D = U.
theorem allPresentations :
    binaryShape = true ∧
    stripe 2730 0 441 = true ∧ stripe 2730 441 441 = true ∧ stripe 2730 882 441 = true ∧
    test511 = true ∧
    test495 = true ∧
    test383 = true ∧
    test510 = true ∧
    test382 = true ∧
    test351 = true ∧
    test367 = true ∧
    test319 = true ∧
    test381 = true ∧
    test506 = true ∧
    test494 = true ∧
    test254 = true :=
  ⟨independentPivots, transformStart, transformMiddle, transformEnd,
   reduction511,
   reduction495,
   reduction383,
   reduction510,
   reduction382,
   reduction351,
   reduction367,
   reduction319,
   reduction381,
   reduction506,
   reduction494,
   reduction254⟩
end DeepKernelCert.Meridian
