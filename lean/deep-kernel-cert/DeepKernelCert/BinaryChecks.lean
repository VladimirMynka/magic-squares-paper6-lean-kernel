import DeepKernelCert.BinaryOps
namespace DeepKernelCert.Meridian
set_option maxHeartbeats 0
set_option maxRecDepth 100000

theorem independentPivots : binaryShape = true := by decide +kernel
theorem transformStart : stripe 2730 0 441 = true := by decide +kernel
theorem transformMiddle : stripe 2730 441 441 = true := by decide +kernel
theorem transformEnd : stripe 2730 882 441 = true := by decide +kernel
end DeepKernelCert.Meridian
