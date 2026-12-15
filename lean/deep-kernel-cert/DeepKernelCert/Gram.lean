import DeepKernelCert.LatticeOps
import DeepKernelCert.ActionData

namespace DeepKernelCert.NS
set_option maxHeartbeats 0
set_option maxRecDepth 100000

abbrev Curves := List (Nat × Nat × Nat)
def pop (m : Nat) := (List.range 9).countP fun i => m.testBit i
def degree (m : Nat) := 1 <<< (pop m - 1)

-- Exchange the row and column address bits one at a time.
def stage (s lo hi : Nat) : List (List Nat) → List (List Nat)
  | u::v::xs =>
    let l := u.zipWith (fun x y => (x &&& lo) ||| ((y &&& lo) <<< s)) v
    let h := u.zipWith (fun x y => ((x &&& hi) >>> s) ||| (y &&& hi)) v
    (l ++ h) :: stage s lo hi xs
  | xs => xs

def transpose (n : Nat) (xs : List Nat) :=
  let b := (n-1).log2+1
  let size := 1 <<< b
  let full := (1 <<< (32*size))-1
  let init := (xs ++ List.replicate (size-n) 0).map fun v => [v]
  let out := (List.range b).foldl (fun rows k =>
    let s := 32 <<< k
    let lo := full / ((1 <<< s)+1)
    stage s lo (lo <<< s) rows) init
  (out.headD []).take n

-- Use G/2 modulo a²/2. Store the negative diagonal magnitudes.
def norm (m r l : Nat) :=
  m/4 * (if pop r == 4 then 2 else if l == 1 then 16 else
         if l ≥ 2 then 8 else if r == 495 then 6 else 4)

def gramRows (t q : Nat) (cs : Curves) (xs : List Nat) :=
  let m := degree t
  let mask := (q-1)*ones xs.length
  let z := table xs
  let ds := (q-m/2) :: (cs.map fun (r,_,l) => norm m r l % q)
  let pairs := (cs.zip cs.tail).zipIdx.filterMap fun ((u,v),i) =>
    if u.1 == v.1 && u.2.1 == v.2.1 then some (i+1) else none
  xs.zipIdx.map fun (x,i) =>
    let c := q - (ds[i]?.getD 1)
    let w := if pairs.contains i then lookup z (i+1) 9 else 0
    let v := if i > 0 && pairs.contains (i-1) then lookup z (i-1) 9 else 0
    (x*c + (v+w)*(m/2)) &&& mask

-- The largest modulus is 2048. Even 512 products fit in a 32-bit lane.
def dotPacked : Table → Nat → Nat → Nat
  | .leaf v, _, r => r*v
  | .fork l h, b, r =>
    if r == 0 then 0 else
    let s := 32 <<< (b-1)
    dotPacked l (b-1) (r % (1 <<< s)) + dotPacked h (b-1) (r >>> s)

def integral (t a : Nat) (cs : Curves) (x : List Nat) :=
  let n := x.length
  let q := a*a/2
  let mask := (q-1)*ones n
  let rows := x.map (· &&& mask)
  let g := table (gramRows t q cs rows)
  (transpose n rows).all fun r => dotPacked g 9 r &&& mask == 0
end DeepKernelCert.NS
