import DeepKernelCert.Isolation
import DeepKernelCert.SignedChecks
import DeepKernelCert.FreeBraidChecks
import DeepKernelCert.MeridianReduction
import DeepKernelCert.DualChecks
import DeepKernelCert.Hermite
import DeepKernelCert.HermiteSmall
import DeepKernelCert.GramChecks
import DeepKernelCert.Cohomology511
import DeepKernelCert.CohomologyChecks

namespace DeepKernelCert.NS
theorem allMasks :
    dualCheck 426 64 596 h511 x511 = true ∧
    (raw511.length = 426 ∧ x511.length = 426 ∧
    (raw511.zipIdx.map fun (r,i) => (r >>> (16*i))%65536).prod = 1 <<< 596 ∧
    raw511.zipIdx.all (fun (r,i) => r >>> (16*426) == 0 && r % (1 <<< (16*i)) == 0) = true ∧
    divisible 64 ((raw511.drop 0).take 96) x511 = true ∧
    divisible 64 ((raw511.drop 96).take 96) x511 = true ∧
    divisible 64 ((raw511.drop 192).take 96) x511 = true ∧
    divisible 64 ((raw511.drop 288).take 138) x511 = true) ∧
    integral 511 64 curves511 x511 = true ∧
    cohomology 511 64 curves511 nodes511 h511 x511 222 3 = true ∧
    dualCheck 150 32 267 h495 x495 = true ∧
    sameHermite 32 267 raw495 x495 = true ∧
    integral 495 32 curves495 x495 = true ∧
    cohomology 495 32 curves495 nodes495 h495 x495 82 3 = true ∧
    dualCheck 164 32 222 h383 x383 = true ∧
    sameHermite 32 222 raw383 x383 = true ∧
    integral 383 32 curves383 x383 = true ∧
    cohomology 383 32 curves383 nodes383 h383 x383 86 1 = true ∧
    dualCheck 157 32 244 h510 x510 = true ∧
    sameHermite 32 244 raw510 x510 = true ∧
    integral 510 32 curves510 x510 = true ∧
    cohomology 510 32 curves510 nodes510 h510 x510 86 2 = true ∧
    dualCheck 56 16 91 h382 x382 = true ∧
    sameHermite 16 91 raw382 x382 = true ∧
    integral 382 16 curves382 x382 = true ∧
    cohomology 382 16 curves382 nodes382 h382 x382 30 1 = true ∧
    dualCheck 61 16 89 h351 x351 = true ∧
    sameHermite 16 89 raw351 x351 = true ∧
    integral 351 16 curves351 x351 = true ∧
    cohomology 351 16 curves351 nodes351 h351 x351 32 0 = true ∧
    dualCheck 54 16 85 h367 x367 = true ∧
    sameHermite 16 85 raw367 x367 = true ∧
    integral 367 16 curves367 x367 = true ∧
    cohomology 367 16 curves367 nodes367 h367 x367 31 1 = true ∧
    dualCheck 57 16 75 h319 x319 = true ∧
    sameHermite 16 75 raw319 x319 = true ∧
    integral 319 16 curves319 x319 = true ∧
    cohomology 319 16 curves319 nodes319 h319 x319 32 0 = true ∧
    dualCheck 60 16 66 h381 x381 = true ∧
    sameHermite 16 66 raw381 x381 = true ∧
    integral 381 16 curves381 x381 = true ∧
    cohomology 381 16 curves381 nodes381 h381 x381 33 0 = true ∧
    dualCheck 56 16 92 h506 x506 = true ∧
    sameHermite 16 92 raw506 x506 = true ∧
    integral 506 16 curves506 x506 = true ∧
    cohomology 506 16 curves506 nodes506 h506 x506 32 1 = true ∧
    dualCheck 54 32 106 h494 x494 = true ∧
    sameHermite 32 106 raw494 x494 = true ∧
    integral 494 32 curves494 x494 = true ∧
    cohomology 494 32 curves494 nodes494 h494 x494 30 2 = true ∧
    dualCheck 58 32 101 h254 x254 = true ∧
    sameHermite 32 101 raw254 x254 = true ∧
    integral 254 32 curves254 x254 = true ∧
    cohomology 254 32 curves254 nodes254 h254 x254 36 1 = true :=
  ⟨dual511,
   hermite511,
   gram511,
   cohomology511,
   dual495,
   hermite495,
   gram495,
   cohomology495,
   dual383,
   hermite383,
   gram383,
   cohomology383,
   dual510,
   hermite510,
   gram510,
   cohomology510,
   dual382,
   hermite382,
   gram382,
   cohomology382,
   dual351,
   hermite351,
   gram351,
   cohomology351,
   dual367,
   hermite367,
   gram367,
   cohomology367,
   dual319,
   hermite319,
   gram319,
   cohomology319,
   dual381,
   hermite381,
   gram381,
   cohomology381,
   dual506,
   hermite506,
   gram506,
   cohomology506,
   dual494,
   hermite494,
   gram494,
   cohomology494,
   dual254,
   hermite254,
   gram254,
   cohomology254⟩
end DeepKernelCert.NS
