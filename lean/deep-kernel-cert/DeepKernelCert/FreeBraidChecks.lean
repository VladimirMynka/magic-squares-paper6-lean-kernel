import DeepKernelCert.FreeBraid
import DeepKernelCert.MeridianReduction
namespace DeepKernelCert.Meridian
set_option maxHeartbeats 0
set_option maxRecDepth 100000

theorem braid511 : freeTest 511 relations511 = true ∧
    exceptionalTest 511 NS.curves511 NS.nodes511 relations511 = true := by decide +kernel
theorem braid495 : freeTest 495 relations495 = true ∧
    exceptionalTest 495 NS.curves495 NS.nodes495 relations495 = true := by decide +kernel
theorem braid383 : freeTest 383 relations383 = true ∧
    exceptionalTest 383 NS.curves383 NS.nodes383 relations383 = true := by decide +kernel
theorem braid510 : freeTest 510 relations510 = true ∧
    exceptionalTest 510 NS.curves510 NS.nodes510 relations510 = true := by decide +kernel
theorem braid382 : freeTest 382 relations382 = true ∧
    exceptionalTest 382 NS.curves382 NS.nodes382 relations382 = true := by decide +kernel
theorem braid351 : freeTest 351 relations351 = true ∧
    exceptionalTest 351 NS.curves351 NS.nodes351 relations351 = true := by decide +kernel
theorem braid367 : freeTest 367 relations367 = true ∧
    exceptionalTest 367 NS.curves367 NS.nodes367 relations367 = true := by decide +kernel
theorem braid319 : freeTest 319 relations319 = true ∧
    exceptionalTest 319 NS.curves319 NS.nodes319 relations319 = true := by decide +kernel
theorem braid381 : freeTest 381 relations381 = true ∧
    exceptionalTest 381 NS.curves381 NS.nodes381 relations381 = true := by decide +kernel
theorem braid506 : freeTest 506 relations506 = true ∧
    exceptionalTest 506 NS.curves506 NS.nodes506 relations506 = true := by decide +kernel
theorem braid494 : freeTest 494 relations494 = true ∧
    exceptionalTest 494 NS.curves494 NS.nodes494 relations494 = true := by decide +kernel
theorem braid254 : freeTest 254 relations254 = true ∧
    exceptionalTest 254 NS.curves254 NS.nodes254 relations254 = true := by decide +kernel
end DeepKernelCert.Meridian
