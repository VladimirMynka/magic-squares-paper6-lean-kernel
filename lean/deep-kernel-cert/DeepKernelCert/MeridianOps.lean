import DeepKernelCert.Gram
namespace DeepKernelCert.Meridian
set_option maxHeartbeats 0
set_option maxRecDepth 100000

-- Free edge terms, signed curve terms, exceptional column per sheet,
-- sheet indices selected for the rank witness.
abbrev Relation := List Nat × List Nat × List Nat × List Nat

def fill (n : Nat) := (1 <<< n)-1
def ones (n : Nat) := fill (16*n) / 65535
def flip (m k : Nat) := if (1 <<< k) < m then 1 <<< k else m-1
def stack (w : Nat) (rs : List Nat) := rs.foldr (fun v z => v ||| (z <<< w)) 0

def swaps (b width : Nat) :=
  let full := fill (width <<< b)
  (List.range b).map fun i =>
    let s := width <<< i
    (1 <<< i, s, full / ((1 <<< s)+1))

-- Translate sheet index by XOR, simultaneously for each coefficient.
def perm (ms : List (Nat × Nat × Nat)) (u v : Nat) :=
  ms.foldl (fun x (bit,s,lo) =>
    if u &&& bit == 0 then x else
    ((x &&& lo) <<< s) ||| ((x >>> s) &&& lo)) v

def shrink (n q : Nat) (xs : List Nat) :=
  let b := (n-1).log2+1
  let full := fill (32 <<< b)
  let ms := (List.range b).map fun k =>
    let s := 16 <<< k
    (s,full / ((1 <<< (2*s))+1))
  let low := NS.ones n * (q-1)
  xs.map fun x => ms.foldl (fun v (s,mask) => (v ||| (v >>> s)) &&& mask) (x &&& low)

def character (t r : Nat) :=
  ((List.range 9).filter (fun i => t.testBit i)).foldr
    (fun i c => 2*c + (r >>> i)%2) 0

def wave (b n q r x : Nat) :=
  let pad := q * ones n
  ((List.range b).foldl (fun (u,v) i =>
    let s := 16*n <<< i
    if r.testBit i then (u ||| (v <<< s),v ||| (u <<< s))
    else (u ||| (u <<< s),v ||| (v <<< s))) (x,pad-x)).1

def freeRows (b n q : Nat) (ys : List (List Nat)) :=
  let m := 1 <<< b
  let ms := swaps b (16*n)
  let pad := q * ones (m*n)
  let mask := (q-1)*ones (m*n)
  ys.zipIdx.map fun (vs,k) =>
    let z := stack (16*n) vs
    (pad+z-perm ms (flip m k) z) &&& mask

def magnitude (z : Nat) := if z%16 < 8 then 8-z%16 else z%16-8
def scale (pad z v : Nat) :=
  if z%16 < 8 then (8-z%16)*(pad-v) else (z%16-8)*v

def edge (m z : Nat) :=
  let i := z/16
  let j := i ^^^ flip m (i/m)
  if z%2 == 0 then 0 else (1 <<< i) ||| (1 <<< j)

-- The boundary of each base relation must vanish as an integer.
def boundary (m : Nat) (zs : List Nat) :=
  let p := zs.foldl (fun (l,r) z =>
    let i := z/16 % m
    let j := i ^^^ flip m (z/16/m)
    let a := magnitude z <<< (16*i)
    let b := magnitude z <<< (16*j)
    if z%16 < 8 then (l+b,r+a) else (l+a,r+b)) (0,0)
  p.1 == p.2

structure Env where
  n : Nat
  b : Nat
  q : Nat
  free : List Nat
  curves : NS.Table
  x : NS.Table
  ms : List (Nat × Nat × Nat)
  fs : List (Nat × Nat × Nat)
  pad : Nat

def setup (t a : Nat) (cs : NS.Curves) (xs : List Nat) (ys : List (List Nat)) :=
  let b := NS.pop t-1
  let m := 1 <<< b
  let n := xs.length
  let q := 2*a
  let xx := shrink n q xs
  let cc := (0::cs.map (fun c => character t c.1)).zipWith (wave b n q) xx
  let fs := (swaps b 1).map fun (bit,s,l) =>
    (bit,s,l*(fill (m*(b+1))/fill m))
  Env.mk n b q (freeRows b n q ys) (NS.table cc) (NS.table xx)
    (swaps b (16*n)) fs (q*ones (m*n))

def numerator (e : Env) (r : Relation) :=
  let (us,cs,es,_) := r
  let m := 1 <<< e.b
  let u := us.foldl (fun w z =>
    let v := e.free[z/16/m]!
    w + scale e.pad z (perm e.ms (z/16%m) v)) 0
  let c := cs.foldl (fun w z => w + scale e.pad z (NS.lookup e.curves (z/16) 9)) 0
  u + c + stack (16*e.n) (es.map fun i => NS.lookup e.x i 9)

def valid (e : Env) (r : Relation) :=
  let (us,cs,es,ids) := r
  let m := 1 <<< e.b
  (us.map magnitude).sum + (cs.map magnitude).sum + 1 < 512 &&
  us.all (fun z => z/16 < m*(e.b+1)) &&
  cs.all (fun z => z/16 < e.n) &&
  (es.isEmpty || es.length == m) && es.all (· < e.n) &&
  ids.all (· < m) && boundary m us &&
  numerator e r &&& ((e.q/2-1)*ones (m*e.n)) == 0

def extract (e : Env) (r : Relation) :=
  let m := 1 <<< e.b
  let w := 16*e.n
  let a := e.q/2
  let f := r.1.foldl (fun s z => s ^^^ edge m z) 0
  let v := numerator e r
  let mask := a*ones e.n
  r.2.2.2.map fun i =>
    let z := ((v >>> (i*w)) &&& mask) / a
    perm e.fs i f ||| (z <<< (m*(e.b+1)))

def presentation (e : Env) (rs : List Relation) (ys : List (List Nat)) :=
  let m := 1 <<< e.b
  let mask := (e.q-1)*ones e.n
  ys.length == e.b+1 && ys.all (fun y => y.length == m &&
    y.all (fun v => v &&& mask == v)) && rs.all (valid e)

-- Pivot search at the lowest set bit. A zero leaf means no pivot.
def blank : Nat → NS.Table
  | 0 => .leaf 0
  | b+1 => let t := blank b; .fork t t

def put : NS.Table → Nat → Nat → Nat → NS.Table
  | _, _, 0, v => .leaf v
  | .leaf _, _, _+1, _ => .leaf 0
  | .fork l r, i, b+1, v =>
    if i.testBit b then .fork l (put r i b v) else .fork (put l i b v) r

def seek : NS.Table → Nat → Nat → Nat → Nat × Nat
  | .leaf v, _, j, _ => (j,v)
  | .fork l r, b, j, bits =>
    let k := j + (1 <<< (b-1))
    if bits % (1 <<< k) == 0 then seek r (b-1) k bits
    else seek l (b-1) j bits

def pivotRow (p : NS.Table) (b : Nat) : Nat → Nat → Option NS.Table
  | 0, _ => none
  | fuel+1, row =>
    if row == 0 then none else
    let (j,v) := seek p b 0 row
    if v == 0 then some (put p j b row)
    else pivotRow p b fuel (row ^^^ v)

def independent (b : Nat) (rows : List Nat) :=
  let width := 1 <<< b
  (rows.foldlM (fun p v =>
    if v >>> width == 0 then pivotRow p b width v else none) (blank b)).isSome

def check (t a : Nat) (cs : NS.Curves) (xs : List Nat) (rs : List Relation)
    (ys : List (List Nat)) :=
  let e := setup t a cs xs ys
  let m := 1 <<< e.b
  let count := (e.b+1)*m/2-m+1 + xs.length
  let rows := rs.flatMap (extract e)
  presentation e rs ys && rows.length == count &&
    independent (((e.b+1)*m+16*e.n-1).log2+1) rows

end DeepKernelCert.Meridian
