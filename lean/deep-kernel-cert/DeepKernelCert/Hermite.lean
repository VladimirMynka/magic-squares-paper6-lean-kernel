import DeepKernelCert.RawOps
import DeepKernelCert.RawPart0
import DeepKernelCert.RawPart1
import DeepKernelCert.RawPart2
import DeepKernelCert.RawPart3
namespace DeepKernelCert.NS
set_option maxHeartbeats 0
set_option maxRecDepth 100000

theorem hermite511 :
    raw511.length = 426 ∧ x511.length = 426 ∧
    (raw511.zipIdx.map fun (r,i) => (r >>> (16*i))%65536).prod = 1 <<< 596 ∧
    raw511.zipIdx.all (fun (r,i) => r >>> (16*426) == 0 && r % (1 <<< (16*i)) == 0) = true ∧
    divisible 64 ((raw511.drop 0).take 96) x511 = true ∧
    divisible 64 ((raw511.drop 96).take 96) x511 = true ∧
    divisible 64 ((raw511.drop 192).take 96) x511 = true ∧
    divisible 64 ((raw511.drop 288).take 138) x511 = true :=
  ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
   rawPart0, rawPart1, rawPart2, rawPart3⟩
end DeepKernelCert.NS
