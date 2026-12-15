import DeepKernelCert.Directory
import DeepKernelCert.OrbitChecks
import DeepKernelCert.ActionData

namespace DeepKernelCert.Posted
set_option maxHeartbeats 0
set_option maxRecDepth 100000

def grid : List Vec :=
  ([-1,0,1] : List Int).flatMap fun s => [-1,0,1].map fun t => (1,s,t)
def restrictLine (l u : Vec) : Int × Int :=
  let (a,b,c) := l
  let (_,s,t) := u
  if c != 0 then (c-t*a,c*s-t*b) else
  if b != 0 then (b-s*a,b*t) else (s,t)
def prop (x y : Int × Int) := x.1*y.2 == x.2*y.1

def signed (id : Nat) : List Equation :=
  let w := code id / 256
  ((raw id).foldl (fun (i,eqs) l =>
    let ts := l.tail.zipIdx.map fun ((a,b,x),j) =>
      (if w.testBit (i+j) then -a else a,b,x)
    (i+l.tail.length,eqs ++ [l.head! :: ts])) (0,[])).2

def times (n : Int) (v : Int × Int) := (n*v.1,n*v.2)
def linearOK (vs : List (Int × Int)) (l : Equation) :=
  let v := fun t : Term => vs[t.2.2.head!]!
  let sq := fun t : Term => times (t.1*t.1*rad t.2.1) (v t)
  if l.head!.2.2.length == 2 then
    l.all (fun (_,b,x) => b == 0 && x == [x.head!,x.head!]) &&
    (l.foldl (fun (p,q) t => (p+t.1*(v t).1,q+t.1*(v t).2)) (0,0)) == (0,0)
  else
    l.all (fun t => t.2.2.length == 1) &&
    (if l.length == 1 then v l.head! == (0,0) else
      l.length == 2 && v l.head! != (0,0) && v l[1]! != (0,0) &&
      sq l.head! == sq l[1]!)

def treeOK (vs : List (Int × Int)) (eqs : List Equation) (n : Nat) :=
  let edges := eqs.filter fun l => l.length == 2 && l.head!.2.2.length == 1
  let ids := List.range 9
  let reps := edges.foldl (fun rs e =>
    let i := rs[e.head!.2.2.head!]!
    let j := rs[e[1]!.2.2.head!]!
    rs.map fun k => if k == i then j else k) ids
  n == 1 <<< edges.length && edges.length + reps.eraseDups.length == 9 &&
  ids.all fun i => (List.range i).all fun j =>
    if vs[i]! == (0,0) || vs[j]! == (0,0) then reps[i]! != reps[j]!
    else (reps[i]! == reps[j]!) == prop vs[i]! vs[j]!

def restricted (l : Vec) (r : Nat) :=
  (List.range 9).filterMap fun i =>
    if r.testBit i then some (restrictLine l grid[i]!) else none
def paired (ps : List (Int × Int)) :=
  ps.all fun p => p != (0,0) && ps.countP (prop p) == 2

def splitting (l : Vec) (r : Nat) :=
  let ps := restricted l r
  let a := (ps.map fun (x,y) => if x == 0 then y else x).prod
  (List.range 8).findIdx fun k =>
    let d := a*rad k
    d > 0 && Nat.sqrt d.toNat ^ 2 == d.toNat

def lineBlocks := (blocks.drop 10).zip lineList
def lineOK (b : Block) (l : Vec) :=
  let eqs := signed b.1
  let vs := orderAS.map fun j => restrictLine l grid[j]!
  sameRecord b.1 eqs && eqs.all (linearOK vs) && treeOK vs eqs b.2.1 &&
  (spectrum b).all (fun r => !four.contains r || paired (restricted l r)) &&
  b.2.2.2.all (fun r => paired (restricted l r) && splitting l r < 8)

def lineLedger := lineBlocks.flatMap fun (b,l) =>
  b.2.2.2.map fun r => (r,splitting l r,0)
def curveKey (c : Nat × Nat × Nat) := 32*c.1 + 4*c.2.1 + c.2.2
def keyCounts (cs : List (Nat × Nat × Nat)) :=
  cs.foldl (fun w c => w + (1 <<< (8*curveKey c))) 0
def highCurves := NS.curves511.filter fun c => weight 9 c.1 ≥ 6
def axes (r : Nat) := lineBlocks.filterMap fun (b,l) =>
  if b.2.2.2.contains r && splitting l r == 0 then some l else none

def lineTest :=
  lineList.length == 33 && lineBlocks.all (fun (b,l) => lineOK b l) &&
  ((blocks.drop 10).foldl (fun p b => (p.1+b.2.1,p.2 && p.1 == b.1)) (1,true)) == (417,true)
def ledgerTest :=
  four == (NS.curves511.filter (fun c => weight 9 c.1 == 4)).map Prod.fst &&
  keyCounts (lineLedger ++ [(427,4,1),(238,4,1),(495,0,0),(495,1,2),(495,4,3)])
    == keyCounts highCurves &&
  lineList[18]! == (1,0,0) && paired (restricted lineList[18]! 495) &&
  splitting lineList[18]! 495 == 0 && (blocks.drop 10)[18]!.1 == 305 &&
  [238,427,350,245,413,371].all (fun r => axes r == [(0,1,0),(0,0,1)])
end DeepKernelCert.Posted
