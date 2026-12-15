import DeepKernelCert.Directory
import DeepKernelCert.OrbitChecks
import DeepKernelCert.ActionData

namespace DeepKernelCert.Posted
set_option maxHeartbeats 0
set_option maxRecDepth 100000

-- Columns of a diagonal block over F₃, stored as disjoint bit sets
-- of positive and negative entries. Row positions are orbit translates.
abbrev Col := Nat × Nat
abbrev Echelon := List (Nat × Col)

def add3 (full : Nat) (u v : Col) : Col :=
  let a := full ^^^ (u.1 ||| u.2)
  let b := full ^^^ (v.1 ||| v.2)
  ((a &&& v.1) ||| (b &&& u.1) ||| (u.2 &&& v.2),
   (a &&& v.2) ||| (b &&& u.2) ||| (u.1 &&& v.1))

def clear3 (full : Nat) (u : Col) (p : Nat × Col) :=
  if u.1.testBit p.1 then add3 full u p.2.swap
  else if u.2.testBit p.1 then add3 full u p.2 else u

def insert3 (full : Nat) (ps : Echelon) (v : Nat) :=
  let u := ps.foldl (clear3 full) (full ^^^ v,v)
  let nz := u.1 ||| u.2
  if nz == 0 then ps else
  let i := nz.log2
  ps ++ [(i,if u.1.testBit i then u else u.swap)]

-- Labels (character, representative). Four-sets are one-dimensional.
-- The two last octic labels denote Q₁ and Q₂.
abbrev Label := Nat × Nat
def late (b : Block) := [145,161,273,289,369,385].contains b.1
def order := (blocks.drop 10).filter (!late ·) ++ blocks.take 10 ++
  (blocks.drop 10).filter late

def lineTargets (b : Block) :=
  if b.1 == 473 then [427] else if b.1 == 769 then [238] else b.2.2.2

def targets (b : Block) (r : Nat) : Option Label :=
  if r == 0 then some (0,0) else
  if four.contains r then some (r,0) else
  if (lineTargets b).contains r || (r == 495 && b.1 == 305) then some (r,b.1)
  else none

def basisLabels : List Label := [(0,0)] ++ four.map (·,0) ++ sextic.map Prod.swap ++
  [(427,473),(238,769),(495,305),(495,949),(495,950)]

-- Unassigned character components may have arbitrary coefficients
-- only in directions already covered by previous diagonal blocks.
def covered (prior : List Label) (b : Block) (r : Nat) :=
  if (targets b r).isSome then true else
    (basisLabels.filter fun d => d.1 == r).all prior.contains

structure Result where
  labels : List Label
  ids : List Nat
  valid : Bool
  deriving Inhabited

def step (s : Result) (b : Block) : Result :=
  let rs := rows b
  let cols := rs.filterMap fun (r,v) => do
    let d ← targets b r
    if s.labels.contains d then none else some (d,v)
  let full := (1 <<< b.2.1)-1
  let ps := (cols.map Prod.snd).foldl (insert3 full) []
  let ok := rs.all (fun (r,v) => v ≤ full && covered s.labels b r) &&
    ps.length == cols.length && ps.all (fun p => p.1 < b.2.1)
  ⟨s.labels ++ cols.map Prod.fst,s.ids ++ ps.map (fun p => idAt b p.1),s.valid && ok⟩

def minor := order.foldl step ⟨[],[],true⟩

-- Use a bitset to check distinct one-based record indices.
def distinctIds : List Nat → Nat → Bool
  | [], _ => true
  | i::is, seen => 0 < i && i ≤ 948 && !seen.testBit i &&
      distinctIds is (seen ||| (1 <<< i))

def selected := minor.ids
def postedTest :=
  minor.valid && selected.length == 168 && distinctIds selected 0 &&
  minor.labels.length == 168 && minor.labels.eraseDups.length == 168 &&
  (basisLabels.take 168).all minor.labels.contains

theorem postedMinor : postedTest = true := by decide +kernel

end DeepKernelCert.Posted
