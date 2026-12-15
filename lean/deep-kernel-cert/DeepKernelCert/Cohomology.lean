import DeepKernelCert.Action

namespace DeepKernelCert.NS
set_option maxHeartbeats 0
set_option maxRecDepth 100000

def write : Table → Nat → Nat → Nat → Table
  | _, _, 0, v => .leaf v
  | .leaf _, _, _+1, _ => .leaf 0
  | .fork l r, i, b+1, v =>
    if i.testBit b then .fork l (write r i b v) else .fork (write l i b v) r

-- Locate the first unit and read its pivot in one traversal. The
-- argument has only bit zero of each lane set or clear.
def pivot : Table → Nat → Nat → Nat → Nat × Nat
  | .leaf v, _, j, _ => (j,v)
  | .fork l r, b, j, bits =>
    let k := j + (1 <<< (b-1))
    if bits % (1 <<< (32*k)) == 0 then pivot r (b-1) k bits
    else pivot l (b-1) j bits

structure Basis where
  data : Table
  rank : Nat

def emptyBasis : Basis := ⟨table [],0⟩

-- A unit pivot clears any odd entry in that column. Once all entries
-- are even, record the remaining relation divided by two.
def reduceFour (u : Nat) (p : Basis) : Nat → Nat → Basis × Nat
  | 0, r => (p,r)
  | fuel+1, r =>
    let odd := r &&& u
    if odd == 0 then (p,r) else
    let (j,v) := pivot p.data 9 0 odd
    let c := (r >>> (j*32))%4
    if v == 0 then
      (⟨write p.data j 9 (c*r &&& (3*u)),p.rank+1⟩,0)
    else reduceFour u p fuel ((r + (4-c)*v) &&& (3*u))

def insertTwo (u : Nat) (p : Basis) : Nat → Nat → Basis
  | 0, _ => p
  | fuel+1, r =>
    if r == 0 then p else
    let (j,v) := pivot p.data 9 0 r
    if v == 0 then ⟨write p.data j 9 r,p.rank+1⟩
    else insertTwo u p fuel (r ^^^ (v &&& u))

-- The even submodule contains twice every unit pivot row.
-- Once the characteristic-zero rank is reached no further
-- even relations can increase this binary rank.
def ranks (n target : Nat) (rows : List Nat) :=
  let u := ones n
  let (p,es) := rows.foldl (fun (b,evens) r =>
    let (b',e) := reduceFour u b (n+1) r
    (b',if e == 0 then evens else (e/2)::evens)) (emptyBasis,[])
  let q := es.foldl (fun (b : Basis) r =>
    if b.rank == target then b else insertTwo u b (n+1) r) p
  (p.rank,q.rank)

def cohomology (m a : Nat) (cs : Curves) (nodes : List (List Nat))
    (h x : List Nat) (rho d : Nat) :=
  let n := x.length
  let ws := numerators a cs nodes h x
  let target := n-rho
  m < 512 && nodes.all (fun gs => gs.length + 4 == pop m && gs.all (· < 8)) &&
  cs.all (fun c => c.2.1 < 8 && c.1 &&& m == c.1) &&
  1+cs.length+(nodes.map fun gs => 1 <<< gs.length).sum == n &&
  invariants cs nodes == rho && rho+d ≤ n &&
  stable n a ws && ranks n target (quotients n a ws) == (target-d,target)
end DeepKernelCert.NS
