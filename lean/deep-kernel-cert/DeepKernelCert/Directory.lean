import DeepKernelCert.RecordData
import DeepKernelCert.EquationData

namespace DeepKernelCert.Posted
set_option maxHeartbeats 0
set_option maxRecDepth 100000

def orderAS : List Nat := [7,0,5,2,4,6,3,8,1]
def rad (r : Nat) : Int := ([1,-1,2,-2,3,-3,6,-6] : List Int)[r]!
def code (id : Nat) := (directory >>> (48*(id-1))) % (1 <<< 48)
def raw (id : Nat) := templates[code id % 256]!
def parity (t : Term) :=
  t.2.2.foldl (fun m i => m ^^^ (1 <<< orderAS[i]!)) 0
def differences (eqs : List Equation) :=
  eqs.flatMap fun l => l.tail.map fun t => parity t ^^^ parity l.head!
def union (eqs : List Equation) := (differences eqs).foldl (· ||| ·) 0

def idAt (b : Block) (i : Nat) :=
  b.1 + (if 505 ≤ b.1 && b.1 ≤ 511 then 7 else 1)*i

def checkDirectory (b : Block) :=
  let key := code b.1 % 256
  let ms := b.2.2.1
  key < templates.length && differences (raw b.1) == ms.map Prod.fst &&
  (List.range b.2.1).all fun i =>
    let signs := ms.foldr (fun p a => 2*a + (p.2 >>> i)%2) 0
    idAt b i ≤ 948 && code (idAt b i) == key + 256*signs

-- Select every absolute template which misses a required noncentral
-- variable, then check membership for all later records by directory id.
def missingTemplates := templates.foldr (fun eqs s =>
  2*s + if union eqs &&& 495 == 495 then 0 else 1) 0
def laterTest :=
  (List.range 532).all fun i => missingTemplates.testBit (code (417+i) % 256)

def relative (l : Equation) := l.tail.map fun t => decide (t.1*l.head!.1 < 0)
def sameRecord (id : Nat) (eqs : List Equation) :=
  let pos := eqs.map fun l => l.map fun (c,k,x) => (Int.ofNat c.natAbs,k,x)
  let bits := (eqs.flatMap relative).foldr (fun s a => 2*a + if s then 1 else 0) 0
  raw id == pos && code id / 256 == bits

end DeepKernelCert.Posted
