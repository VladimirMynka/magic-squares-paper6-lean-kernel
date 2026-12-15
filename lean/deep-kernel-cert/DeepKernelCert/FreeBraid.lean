import DeepKernelCert.MeridianOps

namespace DeepKernelCert.Meridian
set_option maxHeartbeats 0
set_option maxRecDepth 100000

abbrev Point := Int × Int × Int
abbrev Frac := Int × Int
def fraction (a b : Int) : Frac := if b < 0 then (-a,-b) else (a,b)
abbrev earlier (a b : Frac) := a.1*b.2 < b.1*a.2
def initial (p : Point) :=
  let (a,b,c) := p
  fraction ((4*b+c)*6767) (4*(6767*a+67*b+101*c))
def abscissa (p : Point) :=
  let (m,s,d) := p
  fraction (268*(101*s-m)) (27068*d-404*m-67*(101*s-m))
def grid (i : Nat) : Point := (1,Int.ofNat (i/3)-1,Int.ofNat (i%3)-1)
def dot (u v : Point) := u.1*v.1+u.2.1*v.2.1+u.2.2*v.2.2
def cross (u v : Point) : Point :=
  (u.2.1*v.2.2-u.2.2*v.2.1,u.2.2*v.1-u.1*v.2.2,u.1*v.2.1-u.2.1*v.1)
def bits (t : Nat) := (List.range 9).filter (fun i => t.testBit i)
def sortedBy {α : Type} (key : α → Frac) (xs : List α) :=
  xs.foldr (fun x ys => (ys.takeWhile (fun y => decide (earlier (key y) (key x)))) ++
    x :: (ys.dropWhile (fun y => decide (earlier (key y) (key x))))) []

abbrev Event := Point × List Nat
def events (t : Nat) :=
  let ids := bits t
  let pairs := ids.flatMap fun i => ids.filterMap fun j =>
    if i ≥ j then none else
    let p := cross (grid i) (grid j)
    let bs := ids.filter fun k => dot (grid k) p == 0
    if bs.take 2 == [i,j] then some (p,bs) else none
  sortedBy (fun e : Event => abscissa e.1) pairs

structure Cover where
  m : Nat
  pad : Nat
  mask : Nat
  ms : List (Nat × Nat × Nat)
  ids : List Nat

def cover (t : Nat) :=
  let ids := bits t
  let b := ids.length-1
  let m := 1 <<< b
  let rep := fill (16*m*ids.length)/fill (16*m)
  Cover.mk m (256*ones (m*ids.length)) (255*ones (m*ids.length))
    ((swaps b 16).map (fun (i,s,l) => (i,s,l*rep))) ids

def basisEdge (e : Cover) (k s : Nat) :=
  let i := k*e.m+s
  let j := i ^^^ flip e.m k
  (e.pad+(1 <<< (16*i))-(1 <<< (16*j))) &&& e.mask

def encode (e : Cover) (r : Relation) :=
  (r.1.foldl (fun w z =>
    let i := z/16
    w + scale e.pad z (basisEdge e (i/e.m) (i%e.m))) 0) &&& e.mask

-- Path translation and its free integral weight, reduced modulo 256.
abbrev Path := Nat × Nat
abbrev Strand := Nat × Path
def append (e : Cover) (p r : Path) : Path :=
  (p.1 ^^^ r.1,(p.2 + perm e.ms p.1 r.2) &&& e.mask)
def conj (e : Cover) (p r : Path) : Path :=
  (r.1,(e.pad+p.2+perm e.ms p.1 r.2 - perm e.ms r.1 p.2) &&& e.mask)
def word (e : Cover) (xs : List Strand) :=
  xs.foldl (fun p y => append e p y.2) (0,0)

-- Full twist conjugates each strand by the cluster product.
-- Half twist reverses the order and conjugates by successive prefixes.
def localStep (e : Cover) (bs : List Nat) (xs : List Strand) :=
  let before := xs.takeWhile (fun x => !bs.contains x.1)
  let rest := xs.drop before.length
  let part := rest.take bs.length
  let prod := word e part
  let valid := part.length == bs.length && part.all (fun x => bs.contains x.1)
  let rows := bs.map fun i =>
    let r := (part.find? (fun x => x.1 == i)).get!.2
    (e.pad + (conj e prod r).2 - r.2) &&& e.mask
  let extra := if bs.length == 3 then [(append e prod prod).2] else []
  let moved := (part.foldl (fun (p,ys) x =>
    (append e p x.2, (x.1,conj e p x.2)::ys)) ((0,0),[])).2
  (valid, before ++ moved ++ rest.drop bs.length, rows ++ extra)

def chartTest (t : Nat) :=
  let ev := events t
  let seq := sortedBy (fun i => initial (grid i)) (bits t)
  seq.all (fun i => (initial (grid i)).2 > 0) &&
  (seq.zip seq.tail).all (fun (i,j) => decide (earlier (initial (grid i)) (initial (grid j)))) &&
  ev.all (fun e => (abscissa e.1).2 > 0 && (e.2.length == 2 || e.2.length == 3)) &&
  (ev.zip ev.tail).all (fun (x,y) => decide (earlier (abscissa x.1) (abscissa y.1)))

def freeTest (t : Nat) (rs : List Relation) :=
  let e := cover t
  let start := (sortedBy (fun i => initial (grid i)) e.ids).map fun i =>
    let k := e.ids.idxOf i
    (i,flip e.m k,basisEdge e k 0)
  let (ok,final,ws) := (events t).foldl (fun (ok,xs,out) ev =>
    let (b,ys,next) := localStep e ev.2 xs
    (ok && b,ys,out++next)) (true,start,[(word e start).2])
  rs.all (fun r => (r.1.map magnitude).sum < 256) &&
  chartTest t && ok && final.map Prod.fst == (start.map Prod.fst).reverse && ws == rs.map (encode e)

def triples : List Point :=
  [(1,1,0),(1,0,1),(0,1,-1),(0,0,1),(0,1,1),(1,0,-1),(0,1,0),(1,-1,0)]

def incident (p : Point) :=
  ((List.range 9).filter (fun i => dot p (grid i) == 0)).map (fun i => 1 <<< i) |>.sum

def retained (t : Nat) := triples.filter (fun p => t &&& incident p == incident p)
def ratioClass (z : Int) := ([1,-1,2,-2] : List Int).idxOf z

def nodeData (t : Nat) :=
  (retained t).map fun p =>
    let values := (bits (t-incident p)).map fun i => ratioClass (dot p (grid i))
    values.tail.map (· ^^^ values.head!)

def nodeLabels (t base : Nat) (bs : List Nat) :=
  let ids := bits t
  let r := (bs.map (fun j => 1 <<< j)).sum
  let index := ((retained t).map incident).idxOf r
  let slots := (bits (t-r)).map fun j => ids.idxOf j
  let offset := base + (index <<< slots.tail.length)
  (List.range (1 <<< (ids.length-1))).map fun s =>
    let b := s >>> slots.head!
    offset + slots.tail.foldr (fun i n => 2*n + ((b ^^^ (s >>> i))%2)) 0

def exceptionalTest (t : Nat) (cs : NS.Curves) (nodes : List (List Nat)) (rs : List Relation) :=
  let rows := [[]] ++ (events t).flatMap fun ev =>
    let bs := ev.2
    List.replicate bs.length [] ++
      if bs.length == 3 then [nodeLabels t (cs.length+1) bs] else []
  (retained t).all (fun p => (bits (t-incident p)).all (fun i => ratioClass (dot p (grid i)) < 4)) &&
  nodeData t == nodes && rows == rs.map (fun r => r.2.2.1)

end DeepKernelCert.Meridian
