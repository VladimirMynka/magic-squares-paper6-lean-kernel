namespace DeepKernelCert.Octic
set_option maxHeartbeats 0
set_option maxRecDepth 100000

-- First-lift witnesses I–IV from EightNineCurves, with its pole order convention.
-- Four lifts modulo 25 in the jet table order. After A,B each group of eight
-- is in the basis x^4, x^2*y, x^3, x*y, x^2, y, x, 1.
def lifts : List (List Nat) := [
  [4,5,1,0,10,0,24,0,5,16,11,23,12,9,20,22,22,14,21,11,10,15,4,6,5,11,11,2,12,16,20,3,22,14,21,0,23,0,7,0,2,1,6,13,10,20,19,23,5,21,21,14,10,10,4,19,5,11,6,12,10,5,19,2,5,21],
  [4,20,1,0,15,0,24,0,20,16,11,11,13,12,20,4,3,14,21,2,15,20,4,17,20,11,11,14,13,13,20,21,3,14,21,0,2,0,7,0,23,1,6,16,15,10,19,11,20,21,21,23,15,5,4,8,20,11,6,9,15,15,19,14,20,21],
  [4,20,1,0,15,0,24,0,20,16,11,14,13,13,20,21,3,14,21,23,15,5,4,8,20,11,11,11,13,12,20,4,3,14,21,0,2,0,7,0,23,1,6,9,15,15,19,14,20,21,21,2,15,20,4,17,20,11,6,16,15,10,19,11,20,21],
  [4,5,1,0,10,0,24,0,5,16,11,2,12,16,20,3,22,14,21,14,10,10,4,19,5,11,11,23,12,9,20,22,22,14,21,0,23,0,7,0,2,1,6,12,10,5,19,2,5,21,21,11,10,15,4,6,5,11,6,13,10,20,19,23,5,21]]

-- Pack positive polynomial coefficients in base 2^40. A section is a + b*y.
def baseX : Nat := 1 <<< 40
def sectionSq (p : Nat) (k : Nat) : Nat :=
  let c := fun j => (p >>> (6*(2+8*k+j))) % 64
  let x := baseX
  let a := c 7 + x*(c 6 + x*(c 4 + x*(c 2 + x*c 0)))
  let b := c 5 + x*(c 3 + x*c 1)
  a*a + b*b*(x^3+(p%64)*x+(p/64)%64) + (2*a*b <<< 360)

-- 16 coefficients per grid relation, pure powers first. Negative multipliers
-- have 125 added. Only residues mod 125 will be used.
def evaluateGrid (p : List Nat) : Nat :=
  let q := sectionSq (p.foldr (fun v z => v + 64*z) 0)
  let row := fun k =>
    let i := k/3
    let j := k%3
    q k + (i+j-1)*q 0 + (125-i)*q 3 + (125-j)*q 1
  [2,4,5,6,7].foldr (fun k a => row k + (a <<< 640)) 0

def coord (p i : Nat) := (p >>> (40*i)) % baseX
def column (p : Nat) := (List.range 80).foldr
    (fun i a => (coord p i / 25) % 5 + (a <<< 6)) 0

-- Lane entries after a scaled addition are at most 20. Add 27 per lane
-- to detect entries >= 5 via bit five; the guard never overflows a lane.
def lanes : Nat := ((1 <<< 480)-1)/63
def subFive (v : Nat) := v - 5 * (((v + 27*lanes) &&& (32*lanes)) >>> 5)
def small (v : Nat) := subFive (subFive (subFive (subFive v)))
def digit (v i : Nat) := (v >>> (6*i)) % 64
def eliminate (v : Nat) (entry : Nat × Nat) :=
  let c := digit v entry.1
  if c == 0 then v else small (v+(5-c)*entry.2)
def insertCol (piv : List (Nat × Nat)) (w : Nat) :=
  let v := piv.foldl eliminate w
  if v == 0 then piv else
    let i := (v ^^^ (v-1)).log2 / 6
    piv ++ [(i, small (v * [0,1,3,2,4][digit v i]!))]

-- Independent reduction data in the affine basis of Appendix B, block 3.
def t : List Nat := [1,0,4,0,1,0,0,0]
def f (k : Nat) := [1,0,4,0,1,k,0,k]
def second := [t,[4,3,0,3,1,4,2,1],f 2,[4,3,0,3,1,1,3,4],
  [1,3,2,2,1,0,0,0],f 1,f 3,f 4]
def fourth := [t,[4,2,0,2,1,3,1,2],f 4,[4,2,0,2,1,2,4,3],
  [1,2,2,3,1,0,0,0],f 2,f 1,f 3]
def transpose (v : List (List Nat)) := [0,3,6,1,4,7,2,5].map fun i => v[i]!
def reduction (i : Nat) :=
  let v := [transpose fourth,second,transpose second,fourth][i]!
  [4,0] ++ v.flatMap fun w => [4,7,3,6,2,5,1,0].map fun j => w[j]!

-- Finite differences at step 25, including BOTH curve coefficients.
def jacobian (p : List Nat) :=
  let r := column (evaluateGrid p)
  (List.range 66).map fun i =>
    small (column (evaluateGrid (p.set i (p[i]! + 25))) + 4*r)

def firstLift (p : List Nat) (a b : Nat) :=
  (List.range 66).map fun i =>
    let s := if i < 2 then 0 else p[i]!
    let w := if i == 0 then 4 else if i == 1 then 6 else
      10 - [8,7,6,5,4,3,2,0][(i-2)%8]!
    (p[i]! + 5*(a*s + b*w*p[i]!)) % 25

def obstructed (piv : List (Nat × Nat)) (p : List Nat) :=
  let r := evaluateGrid p
  (List.range 80).all (fun i => coord r i % 25 == 0) &&
    piv.foldl eliminate (column r) != 0

def checkCase (i : Nat) : Bool :=
  let p := lifts[i]!
  let piv := (jacobian p).foldl insertCol []
  let ps := (List.range 25).map fun j => firstLift p (j/5) (j%5)
  p.length == 66 && p.map (· % 5) == reduction i &&
    piv.length == 64 &&
    (ps.map (fun q => (q[0]!, q[2]!))).eraseDups.length == 25 &&
    ps.all (obstructed piv)

theorem obstructionI : checkCase 0 = true := by decide +kernel
theorem obstructionII : checkCase 1 = true := by decide +kernel
theorem obstructionIII : checkCase 2 = true := by decide +kernel
theorem obstructionIV : checkCase 3 = true := by decide +kernel
end DeepKernelCert.Octic
