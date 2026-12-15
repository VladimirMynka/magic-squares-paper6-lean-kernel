import DeepKernelCert.SignedBraid
import DeepKernelCert.MeridianReduction
namespace DeepKernelCert.Meridian
set_option maxHeartbeats 0
set_option maxRecDepth 100000

theorem splittingPlanes : planeTest = true := by decide +kernel
theorem signed511 : traceTest 511 NS.curves511 relations511 = true := by decide +kernel
theorem signed495 : traceTest 495 NS.curves495 relations495 = true := by decide +kernel
theorem signed383 : traceTest 383 NS.curves383 relations383 = true := by decide +kernel
theorem signed510 : traceTest 510 NS.curves510 relations510 = true := by decide +kernel
theorem signed382 : traceTest 382 NS.curves382 relations382 = true := by decide +kernel
theorem signed351 : traceTest 351 NS.curves351 relations351 = true := by decide +kernel
theorem signed367 : traceTest 367 NS.curves367 relations367 = true := by decide +kernel
theorem signed319 : traceTest 319 NS.curves319 relations319 = true := by decide +kernel
theorem signed381 : traceTest 381 NS.curves381 relations381 = true := by decide +kernel
theorem signed506 : traceTest 506 NS.curves506 relations506 = true := by decide +kernel
theorem signed494 : traceTest 494 NS.curves494 relations494 = true := by decide +kernel
theorem signed254 : traceTest 254 NS.curves254 relations254 = true := by decide +kernel
end DeepKernelCert.Meridian
