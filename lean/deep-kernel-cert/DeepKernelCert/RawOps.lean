import DeepKernelCert.LatticeOps
import DeepKernelCert.RawData
namespace DeepKernelCert.NS
set_option maxHeartbeats 0
set_option maxRecDepth 100000

-- Interleave sixteen consecutive rows, reversing the block so the
-- degree-15 convolution coefficient is their scalar product.
def widen (ms : List (Nat × Nat)) (r : Nat) :=
  ms.foldl (fun x (s,m) => (x ||| (x <<< s)) &&& m) r

def stripes (ms : List (Nat × Nat)) : List Nat → List Nat
  | x::y::xs => widen ms ((x <<< 16) ||| y) :: stripes ms xs
  | _ => []

def join : List Nat → List Nat
  | a::b::c::d::e::f::g::h::xs =>
    ((a <<< 224) ||| (b <<< 192) ||| (c <<< 160) ||| (d <<< 128) |||
      (e <<< 96) ||| (f <<< 64) ||| (g <<< 32) ||| h) :: join xs
  | _ => []

def blocked (x : List Nat) (a : Nat) :=
  let n := x.length
  let z := (n-1).log2+1
  let full := (1 <<< (256 <<< z))-1
  let ms := (List.range z).reverse.map fun i =>
    let w := 32 <<< i
    (7*w,(full / ((1 <<< (8*w))-1))*((1 <<< w)-1))
  let mask := (a-1)*ones n
  join (stripes ms ((x.map (· &&& mask)) ++ List.replicate 15 0))

def product (mask : Nat) : List Nat → Nat → Nat
  | [], _ => 0
  | v::vs, r =>
    let c := r % (1 <<< 256)
    let w := if c == 0 then 0 else (c*v) &&& mask
    w + product mask vs (r >>> 256)

def divisible (a : Nat) (rs x : List Nat) :=
  let n := x.length
  let mask := (((1 <<< (256*n))-1)/((1 <<< 256)-1)) * ((a-1) <<< 240)
  let low := (a-1)*(((1 <<< (16*n))-1)/65535)
  let b := blocked x a
  rs.all fun r => product mask b (r &&& low) &&& mask == 0

def sameHermite (a idx : Nat) (rs x : List Nat) :=
  let n := x.length
  rs.length == n && divisible a rs x &&
  (rs.zipIdx.map fun (r,i) => (r >>> (16*i))%65536).prod == 1 <<< idx &&
  rs.zipIdx.all fun (r,i) =>
    r >>> (16*n) == 0 && r % (1 <<< (16*i)) == 0

end DeepKernelCert.NS
