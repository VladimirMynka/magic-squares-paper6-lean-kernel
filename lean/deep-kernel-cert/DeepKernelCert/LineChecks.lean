import DeepKernelCert.LineRecords
namespace DeepKernelCert.Posted
set_option maxHeartbeats 0
set_option maxRecDepth 100000

theorem lineEquations : lineTest = true := by decide +kernel
theorem curveAssignments : ledgerTest = true := by decide +kernel
end DeepKernelCert.Posted
