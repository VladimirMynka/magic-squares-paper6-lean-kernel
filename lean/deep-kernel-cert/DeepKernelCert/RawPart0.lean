import DeepKernelCert.RawOps
namespace DeepKernelCert.NS
set_option maxHeartbeats 0
set_option maxRecDepth 100000
theorem rawPart0 : divisible 64 ((raw511.drop 0).take 96) x511 = true := by decide +kernel
end DeepKernelCert.NS
