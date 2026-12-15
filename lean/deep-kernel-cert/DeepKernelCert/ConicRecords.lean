import DeepKernelCert.LineRecords
namespace DeepKernelCert.Posted
set_option maxHeartbeats 0
set_option maxRecDepth 100000

-- Polynomial routines and plane parametrizations from Picard9of9.
-- Equations are read directly from the normalized directory.
def dot (u v : Vec) : Int := u.1*v.1 + u.2.1*v.2.1 + u.2.2*v.2.2
def cross (u v : Vec) : Vec :=
  (u.2.1*v.2.2-u.2.2*v.2.1, u.2.2*v.1-u.1*v.2.2, u.1*v.2.1-u.2.1*v.1)
abbrev Poly := List Int
def plus : Poly → Poly → Poly
  | [], g => g
  | f, [] => f
  | a::f,b::g => (a+b)::plus f g
def mul : Poly → Poly → Poly
  | [], _ => []
  | a::f,g => plus (g.map (a*·)) (if f.isEmpty then [] else 0::mul f g)
def scale (a : Int) (p : Poly) := p.map (a*·)
def sub (p q : Poly) := plus p (scale (-1) q)
def restrictTo (v : List Poly) (l : Vec) : Poly :=
  plus v[0]! (plus (scale l.2.1 v[1]!) (scale l.2.2 v[2]!))
def product (ps : List Poly) := ps.foldl mul [1]
def centre (m2 : Poly) : Poly :=
  let u := [1,0]
  let v := [0,1]
  let b := sub (sub m2 u) v
  product [sub m2 u,sub m2 v,sub (mul b b) [0,4,0]]
theorem centreEquations :
    centre [0,0] = [0,1,-2,1,0] ∧
    centre [1,1] = [0,0,-4,0,0] ∧
    centre [1,-3] = [0,0,12,-96,192] := by decide +kernel
abbrev Param := Nat × List Poly × List (Nat × Poly)
def params : List Param := [
  (417,[[6,12,6],[30,-12,-6],[-24,24,-24]],[(0,[6,0]),(0,[0,6]),(3,[3,-3]),(5,[4,-2]),(6,[1,1]),(0,[0,0]),(0,[0,0]),(0,[0,0]),(0,[0,0])]),
  (505,[[24,48,24],[24,48,96],[12,96,120]],[(0,[0,0]),(5,[2,8]),(0,[6,12]),(0,[0,0]),(6,[2,2]),(0,[6,0]),(0,[0,0]),(0,[0,0]),(3,[0,6])]),
  (506,[[36,0,0],[-48,48,-48],[-12,48,24]],[(5,[-2,4]),(6,[4,-2]),(6,[2,2]),(0,[0,0]),(0,[6,0]),(3,[0,6]),(0,[0,0]),(0,[0,0]),(0,[0,0])]),
  (507,[[36,0,0],[18,108,54],[36,0,108]],[(6,[3,3]),(3,[3,9]),(0,[0,0]),(6,[3,-3]),(0,[6,0]),(0,[0,0]),(5,[0,6]),(0,[0,0]),(0,[0,0])]),
  (508,[[6,12,6],[6,12,-30],[24,-24,24]],[(0,[0,0]),(0,[0,0]),(0,[0,0]),(0,[0,0]),(6,[1,1]),(5,[-2,4]),(3,[-3,3]),(0,[6,0]),(0,[0,6])]),
  (509,[[24,48,24],[24,48,96],[-12,-96,-120]],[(0,[0,0]),(0,[0,0]),(0,[0,0]),(5,[2,8]),(6,[2,2]),(0,[0,0]),(0,[6,12]),(0,[6,0]),(3,[0,6])]),
  (510,[[54,-108,54],[-72,216,-216],[18,-108,54]],[(3,[-3,9]),(0,[0,0]),(0,[0,0]),(0,[12,-18]),(6,[3,-3]),(0,[0,0]),(0,[6,0]),(5,[0,6]),(0,[0,0])]),
  (511,[[-18,-108,-162],[-18,-108,-54],[72,216,216]],[(0,[0,0]),(0,[0,0]),(6,[3,3]),(0,[0,0]),(3,[3,9]),(5,[6,12]),(0,[0,0]),(0,[6,0]),(5,[0,6])]),
  (473,[[24,24,24],[24,24,-12],[-12,-48,-12]],[(4,[4,2]),(4,[-2,-4]),(4,[-2,2]),(0,[0,0]),(0,[0,0]),(0,[0,0]),(0,[6,6]),(0,[6,0]),(0,[0,6])]),
  (769,[[72,-216,216],[72,-216,108],[36,-216,216]],[(0,[12,-18]),(0,[0,0]),(4,[6,-12]),(0,[6,-18]),(0,[0,0]),(4,[-6,6]),(0,[6,0]),(0,[0,0]),(4,[0,6])])]
def radMul (x y : Nat × Poly) : Nat × Poly :=
  (x.1 ^^^ y.1, scale (rad (x.1 &&& y.1)) (mul x.2 y.2))
def termValue (ls : List Poly) (rs : List (Nat × Poly)) (t : Term) : Nat × Poly :=
  let (a,b,l) := t
  (List.range 9).foldl (fun w i =>
    let n := l.count i
    let x := if n%2 == 0 then w else radMul w rs[i]!
    (List.range (n/2)).foldl (fun y _ => radMul y (0,ls[i]!)) x) (b,[a])

def active (m : Nat) := (List.range 9).filter fun i => m.testBit orderAS[i]!

def conicOK (d : Param) :=
  let (id,v,rs) := d
  let eqs : List Equation := signed id
  let mask := union eqs
  let on := active mask
  let ls := orderAS.map fun i => restrictTo v grid[i]!
  let vec := fun (l : Poly) => (l[0]!,l[1]!,l[2]!)
  let linear := eqs.filter fun (l : Equation) => l.head!.2.2.length == 1
  let piv := linear.map fun (l : Equation) => (if id == 417 then l.getLast! else l.head!).2.2.head!
  let free := on.filter fun j => !piv.contains j
  let a := fun (i : Nat) => rs[i]!.2[0]!
  let b := fun (i : Nat) => rs[i]!.2[1]!
  let point := fun (i : Nat) => grid[orderAS[i]!]!
  sameRecord id eqs && piv.eraseDups.length == linear.length && free.length == 2 &&
  (linear.zip piv).all (fun (l,i) =>
    l.length == 3 && l.all (fun t => t.1 != 0 && t.2.2.length == 1) &&
    (i::free).all (l.map (fun (t : Term) => t.2.2.head!)).contains) &&
  on.any (fun i => on.any fun j => on.any fun k =>
    dot (point i) (cross (point j) (point k)) != 0) &&
  on.all (fun i => on.all fun j => i == j || a i*b j != b i*a j) &&
  dot (vec v[0]!) (cross (vec v[1]!) (vec v[2]!)) != 0 &&
  (List.range 9).all (fun i =>
    if on.contains i then (radMul rs[i]! rs[i]!).2 == ls[i]! else rs[i]!.2 == [0,0]) &&
  eqs.all fun eq =>
    let ts := eq.map (termValue ls rs)
    (eq.all fun t => t.2.2.length == eq.head!.2.2.length &&
      (List.range 9).all fun i => on.contains i || t.2.2.count i % 2 == 0) &&
    (ts.all fun t => t.1 == ts.head!.1) &&
    ((ts.map Prod.snd).foldl plus []).all (· == 0)

def parametrizations :=
  params.map Prod.fst == (blocks.take 10).map Prod.fst && params.all conicOK &&
  ((params.take 8).map (fun p => union (raw p.1) - 16)) ==
    [165,99,225,141,330,270,396,354] &&
  ((params.drop 8).map (fun p => (union (raw p.1),
    p.2.2.foldl (fun w z => w ^^^ z.1) 0))) == [(427,4),(238,4)]

theorem conicEquations : parametrizations = true := by decide +kernel
end DeepKernelCert.Posted
