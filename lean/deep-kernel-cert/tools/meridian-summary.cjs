const masks=[511,495,383,510,382,351,367,319,381,506,494,254]
for (const t of masks)console.log('import DeepKernelCert.Meridian'+t)
console.log(`import DeepKernelCert.BinaryChecks

namespace DeepKernelCert.Meridian
set_option maxHeartbeats 0

-- Three consecutive sets of 441 rows certify every row of S D = U.
theorem allPresentations :
    binaryShape = true ∧
    stripe 2730 0 441 = true ∧ stripe 2730 441 441 = true ∧ stripe 2730 882 441 = true ∧
    ${masks.map(m=>'test'+m+' = true').join(' ∧\n    ')} :=
  ⟨independentPivots, transformStart, transformMiddle, transformEnd,
   ${masks.map(m=>'reduction'+m).join(',\n   ')}⟩
end DeepKernelCert.Meridian`)
