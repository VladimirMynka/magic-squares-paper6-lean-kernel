import DeepKernelCert.LatticeData
namespace DeepKernelCert.NS
set_option maxHeartbeats 0
set_option maxRecDepth 100000

-- X rows have signed offset 8192 per 32-bit lane.
def ones (n : Nat) := ((1 <<< (32*n))-1)/4294967295

-- A small binary lookup tree avoids linear indexing in the kernel.
inductive Table where
  | leaf (v : Nat)
  | fork (l r : Table)

def pair : List Table → List Table
  | a::b::t => .fork a b :: pair t
  | t => t

def build (xs : List Nat) :=
  ((List.range 9).foldl (fun t _ => pair t) (xs.map Table.leaf)).headD (.leaf 0)

def lookup : Table → Nat → Nat → Nat
  | .leaf v, _, _ => v
  | .fork l r, i, b => if i.testBit (b-1) then lookup r i (b-1) else lookup l i (b-1)

-- Pad to a full binary tree. H words are 16-bit (128*column + 64 + value).
def table (xs : List Nat) := build (xs ++ List.replicate (512-xs.length) 0)

def applyRow (t : Table) (bias : Nat) : Nat → Nat → Nat × Nat
  | 0, _ => (0,0)
  | k+1, r =>
    if r == 0 then (0,0) else
    let j := (r%65536)/128
    let c := r%128
    let v := lookup t j 9
    let (a,b) := applyRow t bias k (r >>> 16)
    if c < 64 then (a+(64-c)*bias,b+(64-c)*v)
    else (a+(c-64)*v,b+(c-64)*bias)

def ordered (n : Nat) : Nat → Nat → Nat → Bool
  | 0, _, r => r == 0
  | k+1, i, r =>
    if r == 0 then true else
    let j := r%65536/128
    i ≤ j && j < n && ordered n k (j+1) (r >>> 16)

def dualCheck (n a index : Nat) (h x : List Nat) : Bool :=
  let t := table x
  let bias := 8192*ones n
  h.length == n && x.length == n && n ≤ 512 &&
  x.all (fun r => r &&& (16383 * ones n) == r) &&
  (h.map (fun r => r%128-64)).prod == 1 <<< index &&
  h.zipIdx.all fun (r,i) =>
    let (u,v) := applyRow t bias n r
    ordered n n i r && (r%65536)/128 == i &&
    u == v + (a <<< (32*i))
end DeepKernelCert.NS
