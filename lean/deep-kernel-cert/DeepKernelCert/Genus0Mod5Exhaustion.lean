namespace DeepKernelCert.Line
set_option maxHeartbeats 0
set_option maxRecDepth 100000

-- Polynomial digits from constant term upwards. Used only for D ≤ 4.
def coeff (p i : Nat) := (p >>> (16*i)) % 65536
def red (d p : Nat) :=
  (List.range (d+1)).foldr (fun i a => coeff p i % 5 + (a <<< 16)) 0
def tails : Nat → List Nat
  | 0 => [0]
  | n+1 => (tails n).flatMap fun p => (List.range 5).map fun c => (p+c) <<< 16

def admissible (d t : Nat) :=
  coeff t d != 0 && coeff t (d-1) == 0 &&
  [1,2,3,4].all fun c =>
    (List.range (d+1)).foldr (fun i a => coeff t i + c*a) 0 % 5 != 0

def entries (d : Nat) :=
  (List.range (d/2)).flatMap fun k =>
    let m := k+1
    (tails m).flatMap fun x =>
    (tails m).flatMap fun y =>
    [0,2].flatMap fun j =>
      let a := 1+x
      let b := j+y
      let u := if j == 0 then 1 else 2
      let t := red (2*m) (u*(a*a + 3*a*b + 4*b*b))
      let w := red (2*m) (u*(a*a + b*b))
      if j == 0 && w == t then [] else
      (tails (d-2*m)).filterMap fun h =>
        let v := red d ((1+h)*t)
        if admissible d v then
          let z := red d ((1+h)*w)
          some (v,red (2*d) (z*z))
        else none

-- Force the leading root and successively match the next coefficients.
def square (d p : Nat) : Bool :=
  if p == 0 then true else
  let k := (p ^^^ (p-1)).log2 / 16
  let c := coeff p k
  if k%2 != 0 || (c != 1 && c != 4) then false else
  let z := if c == 1 then 1 else 2
  let inv := if c == 1 then 3 else 4
  let root := (List.range (d-k/2)).foldl (fun r i =>
    let j := k+i+1
    let a := (coeff p j + 4*coeff (r*r) j)*inv % 5
    r + (a <<< (16*(k/2+i+1)))) (z <<< (16*(k/2)))
  red (2*d) (root*root) == p

def rejected (d t v w : Nat) :=
  let x := red (2*d) (v+4*t)
  let z := red (2*d) (w+4*t)
  let ok := fun i j => square d (red (2*d) (t+i*x+j*z))
  !ok 1 2 || t == red (2*d) (v+w) ||
  [1,2,3,4].any (fun c => z == red (2*d) (c*x)) ||
  ([ok 1 1,ok 2 1,ok 2 2].count true < 2)

def run (d : Nat) :=
  let es := entries d
  let ts := (es.map Prod.fst).eraseDups
  let pairs := ts.flatMap fun q =>
    let t := red (2*d) (q*q)
    let ws := (es.filterMap fun (v,w) => if v == q && w != t then some w else none).eraseDups
    ws.flatMap fun v => ws.map fun w => (t,v,w)
  (es.length,pairs.length,pairs.all fun (t,v,w) => rejected d t v w)

theorem degreeTwo : run 2 = (8,18,true) := by decide +kernel
theorem degreeFour : run 4 = (282,1664,true) := by decide +kernel
end DeepKernelCert.Line
