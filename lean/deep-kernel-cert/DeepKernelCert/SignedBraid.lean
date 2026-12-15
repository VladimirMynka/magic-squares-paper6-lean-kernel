import DeepKernelCert.FreeBraid
import DeepKernelCert.Planes
import DeepKernelCert.LineRecords
namespace DeepKernelCert.Meridian
set_option maxHeartbeats 0
set_option maxRecDepth 100000

abbrev Curve := Nat × Nat × Nat
def traces (t : Nat) := (NS.curves511.zip planes).filter fun (c,_) => c.1 &&& t == c.1
def planeTest :=
  planes.length == NS.curves511.length &&
  (traces 511).all fun ((r,k,l),p) =>
    if l > 0 then [(238,4,1),(427,4,1),(495,1,2),(495,4,3)].contains (r,k,l)
    else
      let b := bits r
      let ref := cross (cross (grid b[0]!) (grid b[1]!)) (cross (grid b[2]!) (grid b[3]!))
      (initial p).2 > 0 && Posted.splitting p r == k &&
      Posted.paired (Posted.restricted p r) &&
      (if b.length == 4 then p == ref else
        if r == 495 then p == (1,0,0) else
        Posted.lineBlocks.any fun (block,q) => block.2.2.2.contains r && cross p q == (0,0,0))

abbrev Thread := Nat × Int
def polarity (i : Nat) : Int := if i < 9 then -1 else 1
def product (xs : List Thread) := xs.foldr (fun (i,v) y => v + polarity i * y) 0
def twist (xs : List Thread) :=
  (xs.foldl (fun (s,v,out) (i,w) =>
    (s * polarity i, v+s*w, (i,s*w+(1-polarity i)*v)::out)) (1,0,[])).2.2
def swapAt (xs : List Thread) (j : Nat) (pos : Bool) :=
  let (i,x) := xs[j]!
  let (k,y) := xs[j+1]!
  let next := if pos then [(k,polarity i*y+(1-polarity k)*x),(i,x)]
    else [(k,y),(i,polarity k*(x+(polarity i-1)*y))]
  xs.take j ++ next ++ xs.drop (j+2)
def slide (xs : List Thread) (left : Bool) :=
  (List.range 4).foldl (fun ys k =>
    let j := if left then 3-k else k
    swapAt (swapAt ys (if left then j else j+1) true) (if left then j+1 else j) false) xs

def bounds (l r : Nat) : Int × Int :=
  if l == 1 then (if r == 427 then (-13534,12938) else (-10476,10344))
  else if l == 2 then (-10447,10174) else (-8998,9024)
def param (l r : Nat) (p : Point) :=
  let (m,s,d) := p
  if l == 1 then 3*m*m-4*(s*s+d*d)+(if r == 427 then -4 else 4)*s*d
  else m*m-s*s-(if l == 2 then 1 else -3)*d*d
def contact (r i : Nat) : Point :=
  let (_,s,d) := grid i
  let v := if r == 427 then -s else s
  let p := 6+6*v+3*d
  let a := if p == 0 then 1 else 6*(1+v+d)
  let c := 2*p
  (6*a*a-6*a*c+2*c*c,(if r == 427 then -1 else 1)*(6*a*a-6*a*c+c*c),3*a*a-6*a*c+2*c*c)
def auxiliary (l r : Nat) (plane p : Point) (bs : List Nat) :=
  if bs.isEmpty then (true,[],11) else
  if l == 0 then (true,if dot plane p == 0 then [9] else [],11) else
  if param l r p != 0 then (true,[],11) else
  let (m,s,d) := p
  let der := if l == 1 then 3*m*6767-4*(67*s+101*d)+(if r == 427 then -2 else 2)*(67*d+101*s)
    else m*6767-67*s-(if l == 2 then 1 else -3)*101*d
  let den := 27068*d-404*m-67*(101*s-m)
  let tang := if l == 1 then (bs.find? (fun i => contact r i == p)).getD 11 else
    (bs.find? (fun i => cross (m,-s,(if l == 2 then -1 else 3)*d) (grid i) == (0,0,0))).getD 11
  (der*den != 0,[if der*den < 0 then 9 else 10],tang)

def half (t : Nat) (xs : List Thread) :=
  let ys := twist xs
  if t == 11 then (true,ys) else
  let j := ys.findIdx (fun y => y.1 == t)
  let k := ys.findIdx (fun y => y.1 ≥ 9)
  (j+1 == k || k+1 == j,swapAt ys (min j k) true)

def localSigned (xs : List Thread) (ids : List Nat) (t : Nat) (bs all : List Nat) :=
  let j := xs.findIdx (fun x => ids.contains x.1)
  let part := (xs.drop j).take ids.length
  let (ok,moved) := half t part
  let (ok',full) := half t moved
  let delta := fun i => ((full.lookup i).getD 0)-((part.lookup i).getD 0)
  let valid := part.length == ids.length && part.all (fun x => ids.contains x.1) &&
    ok && ok' && part.map Prod.fst == full.map Prod.fst &&
    ids.all (fun i => (i < 9 && bs.length ≥ 2) || delta i == 0)
  let extra := if all.length == 3 then [if bs.length%2 == 0 then 2*product part else 0] else []
  (valid,xs.take j ++ moved ++ xs.drop (j+ids.length),all.map delta ++ extra)

abbrev Crossing := Frac × Point × List Nat × Nat
def schedule (ev : List Event) (l r : Nat) : List Crossing :=
  let base := ev.map fun (p,bs) => (abscissa p,p,bs,0)
  if l == 0 || l == 2 then base else
  let extra := if l == 1 then (bits r).map fun i =>
    let p := contact r i
    (abscissa p,p,[i],1)
  else [((-12081,10000),(0,0,0),[],2),((30541,10000),(0,0,0),[],3)]
  sortedBy (fun e : Crossing => e.1) (base ++ extra)
def gapOK (xs : List Thread) :=
  xs[4]!.1 == 9 && xs[5]!.1 == 10 && xs[4]!.2 == xs[5]!.2

def traceColumn (ev : List Event) (item : Curve × Point) :=
  let ((r,_,l),plane) := item
  let key := fun i =>
    if i < 9 then initial (grid i) else if l == 0 then initial plane else
    (if i == 9 then (bounds l r).1 else (bounds l r).2,10000)
  let ids := sortedBy key (bits r ++ if l == 0 then [9] else [9,10])
  let start := ids.map fun i => (i,if i < 9 then 0 else if i == 10 && l != 3 then -1 else 1)
  let seq := schedule ev l r
  let (ok,final,out) := seq.foldl (fun (ok,xs,out) (evn : Crossing) =>
    let (_,p,all,kind) := evn
    if kind ≥ 2 then
      let ys := slide xs (kind == 2)
      (ok && gapOK (if kind == 2 then xs else ys),ys,out)
    else
      let bs := List.filter (fun i => r.testBit i) all
      let (v,aux,t) := auxiliary l r plane p bs
      let (valid,ys,rows) := localSigned xs (bs ++ aux) t bs all
      (ok && v && valid && (kind == 0 || (t == List.head! all && dot p (grid t) == 0 &&
          param l r p == 0 && (abscissa p).2 > 0)),ys,if kind == 0 then out ++ rows else out))
      (true,start,[product start])
  let expected := ids.reverse.map (fun i => if i < 9 || l == 0 then i else 19-i)
  (ok && product start == product final && final.map Prod.fst == expected &&
    (ids.zip ids.tail).all (fun (i,j) => decide (earlier (key i) (key j))) &&
    (l == 0 || (seq.zip seq.tail).all (fun (x,y) => decide (earlier x.1 y.1))),out)

def sparseColumn (i : Nat) (xs : List Int) :=
  xs.map (fun v => if v == 0 then [] else [16*i+(v+8).toNat])
def traceTest (t : Nat) (cs : NS.Curves) (rs : List Relation) :=
  let items := traces t
  let ev := events t
  let (ok,rows) := items.zipIdx.foldr (fun (item,i) (ok,rows) =>
    let (valid,col) := traceColumn ev item
    (ok && valid && col.length == rs.length && col.all (fun v => decide (-8 ≤ v ∧ v < 8)),
      List.zipWith (· ++ ·) (sparseColumn (i+1) col) rows)) (true,List.replicate rs.length [])
  ok && items.map Prod.fst == cs && ((9::rows.head!)::rows.tail == rs.map (fun x : Relation => x.2.1))

end DeepKernelCert.Meridian
