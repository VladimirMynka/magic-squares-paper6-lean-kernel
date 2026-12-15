import DeepKernelCert.RawOps
namespace DeepKernelCert.NS
set_option maxHeartbeats 0
set_option maxRecDepth 100000

theorem hermite495 : sameHermite 32 267 raw495 x495 = true := by decide +kernel
theorem hermite383 : sameHermite 32 222 raw383 x383 = true := by decide +kernel
theorem hermite510 : sameHermite 32 244 raw510 x510 = true := by decide +kernel
theorem hermite382 : sameHermite 16 91 raw382 x382 = true := by decide +kernel
theorem hermite351 : sameHermite 16 89 raw351 x351 = true := by decide +kernel
theorem hermite367 : sameHermite 16 85 raw367 x367 = true := by decide +kernel
theorem hermite319 : sameHermite 16 75 raw319 x319 = true := by decide +kernel
theorem hermite381 : sameHermite 16 66 raw381 x381 = true := by decide +kernel
theorem hermite506 : sameHermite 16 92 raw506 x506 = true := by decide +kernel
theorem hermite494 : sameHermite 32 106 raw494 x494 = true := by decide +kernel
theorem hermite254 : sameHermite 32 101 raw254 x254 = true := by decide +kernel
end DeepKernelCert.NS
