import DeepKernelCert.BinaryData
namespace DeepKernelCert.Meridian
set_option maxHeartbeats 0
set_option maxRecDepth 100000

def field (b : Nat) := (1 <<< b)-1

-- Column i of S selects the copies of source row i to XOR. Multiplying
-- by the geometric series at stride w-1 puts bit j at j*w. Masking
-- clears all the other bits before multiplying by the source row.
def stripe (w start count : Nat) :=
  let copy := field ((w-1)*count) / field (w-1)
  let keep := field (w*count) / field w
  let rhs := ((pivots511.drop start).take count).foldr (fun r z => r ||| (z <<< w)) 0
  let lhs := (selected511.zip transform511).foldl (fun z (r,c) =>
    let k := (c >>> start) % (1 <<< count)
    if k == 0 then z else z ^^^ (((k*copy) &&& keep)*r)) 0
  lhs == rhs

def separate : List Nat → Nat → Bool
  | [], _ => true
  | x::xs, seen =>
    let bit := x &&& (x ^^^ (x-1))
    x != 0 && bit &&& seen == 0 && separate xs (seen ||| bit)

def binaryShape :=
  selected511.length == 1323 && transform511.length == 1323 &&
  pivots511.length == 1323 && selected511.all (· < (1 <<< 2730)) &&
  pivots511.all (· < (1 <<< 2730)) && separate pivots511 0
end DeepKernelCert.Meridian
