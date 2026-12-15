import DeepKernelCert.MeridianOps
import DeepKernelCert.BinaryData

namespace DeepKernelCert.Meridian
set_option maxHeartbeats 0
set_option maxRecDepth 100000

-- Gather the binary remainder from the low bits of the 16-bit lanes.
def gatherMasks :=
  (List.range 9).map fun i =>
    let s := 1 <<< i
    (15*s,field8192 / ((1 <<< (32*s))-1) * ((1 <<< (2*s))-1))
where field8192 : Nat := (1 <<< 8192)-1

def compact (r : Nat) :=
  let v := gatherMasks.foldl (fun u (s,m) => (u ||| (u >>> s)) &&& m) (r >>> 2304)
  (r % (1 <<< 2304)) ||| (v <<< 2304)

def fullPresentation (rs : List Relation) (ys : List (List Nat)) :=
  let e := setup 511 64 NS.curves511 NS.x511 ys
  e.n == 426 && e.b == 8 && presentation e rs ys &&
  ((rs.flatMap (extract e)).map compact == selected511)

end DeepKernelCert.Meridian
