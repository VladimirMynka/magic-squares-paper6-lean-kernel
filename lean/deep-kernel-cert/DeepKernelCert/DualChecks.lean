import DeepKernelCert.LatticeOps
namespace DeepKernelCert.NS
set_option maxHeartbeats 0
set_option maxRecDepth 100000
theorem dual511 : dualCheck 426 64 596 h511 x511 = true := by decide +kernel
theorem dual495 : dualCheck 150 32 267 h495 x495 = true := by decide +kernel
theorem dual383 : dualCheck 164 32 222 h383 x383 = true := by decide +kernel
theorem dual510 : dualCheck 157 32 244 h510 x510 = true := by decide +kernel
theorem dual382 : dualCheck 56 16 91 h382 x382 = true := by decide +kernel
theorem dual351 : dualCheck 61 16 89 h351 x351 = true := by decide +kernel
theorem dual367 : dualCheck 54 16 85 h367 x367 = true := by decide +kernel
theorem dual319 : dualCheck 57 16 75 h319 x319 = true := by decide +kernel
theorem dual381 : dualCheck 60 16 66 h381 x381 = true := by decide +kernel
theorem dual506 : dualCheck 56 16 92 h506 x506 = true := by decide +kernel
theorem dual494 : dualCheck 54 32 106 h494 x494 = true := by decide +kernel
theorem dual254 : dualCheck 58 32 101 h254 x254 = true := by decide +kernel
end DeepKernelCert.NS
