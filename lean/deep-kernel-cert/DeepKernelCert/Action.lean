import DeepKernelCert.Gram

namespace DeepKernelCert.NS
set_option maxHeartbeats 0
set_option maxRecDepth 100000

-- For a node orbit, signs of the field ratios give the translations.
def translation (gs : List Nat) (k : Nat) :=
  gs.foldr (fun g z => 2*z + (g >>> k)%2) 0

def exceptional (nodes : List (List Nat)) (k : Nat) (start : Nat) :=
  (nodes.foldl (fun (j,acc) gs =>
    let size := 1 <<< gs.length
    let d := translation gs k
    (j+size,acc ++ (List.range size).map fun i => j+(i ^^^ d))) (start,[])).2

-- Rational fixed rank by decomposing each translation representation
-- into the characters indexed by subsets of the ratio list.
def invariants (cs : Curves) (nodes : List (List Nat)) :=
  1 + cs.countP (fun c => c.2.1 == 0) +
  (nodes.map fun gs =>
    (gs.foldl (fun s g => s ++ s.map (· ^^^ g)) [0]).count 0).sum

-- Rows of (g-I)X mod 4a. The stored offset vanishes modulo 4a.
def difference (cs : Curves) (nodes : List (List Nat)) (x : List Nat)
    (a k : Nat) :=
  let u := ones x.length
  let mask := (4*a-1)*u
  let z := table x
  let fixed := (0 :: cs.map (fun c => c.2.1)).zipIdx.map fun (c,i) =>
    if c.testBit k then ((4*a-2)*lookup z i 9) &&& mask else 0
  let start := cs.length+1
  let perm := exceptional nodes k start
  fixed ++ perm.zipIdx.map fun (j,i) =>
    (lookup z j 9 + (4*a-1)*lookup z (start+i) 9) &&& mask

-- Multiply three blocks simultaneously by a sparse H row.
def timesH (z : Table) (q : Nat) : Nat → Nat → Nat
  | 0, _ => 0
  | k+1, r =>
    if r == 0 then 0 else
    let v := lookup z (r%65536/128) 9
    let c := (r%128+q-64)%q
    c*v + timesH z q k (r >>> 16)

def numerators (a : Nat) (cs : Curves) (nodes : List (List Nat)) (h x : List Nat) :=
  let n := x.length
  let w := 32*n
  let f := difference cs nodes x a
  let z := table ((f 0).zipWith (fun l (m,r) => l + ((m + (r <<< w)) <<< w)) ((f 1).zip (f 2)))
  let mask := (4*a-1)*ones (3*n)
  h.reverse.map fun r => timesH z (4*a) n r &&& mask

def quotients (n a : Nat) (ws : List Nat) :=
  let size := 1 <<< (32*n)
  [0,1,2].flatMap fun k => ws.filterMap fun v =>
    let r := (v >>> (32*n*k)) % size
    if r == 0 then none else some (r/a)

def stable (n a : Nat) (ws : List Nat) :=
  let mask := (a-1)*ones (3*n)
  ws.all fun w => w &&& mask == 0
end DeepKernelCert.NS
