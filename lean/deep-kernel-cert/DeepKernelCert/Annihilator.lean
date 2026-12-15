import DeepKernelCert.PostedMinor

namespace DeepKernelCert.Posted
set_option maxHeartbeats 0
set_option maxRecDepth 100000

abbrev Vector := Fin 426 → Rat
abbrev Ledger := Fin 1204 → Vector

-- Coordinates 0..255 are exceptional. The remaining 170 follow
-- basisLabels. The record ids in the directory are one-based.
def possible (row : Nat) (i : Fin 426) : Bool :=
  if row < 256 then row == i.val else
  if i.val < 256 then true else
  let id := row-255
  let d := basisLabels[i.val-256]!
  if id > 416 then
    if d.1 == 495 then !missingTemplates.testBit (code id % 256)
    else true
  else
    (blocks.drop 10).any fun b =>
      b.1 ≤ id && id < b.1+b.2.1 && (spectrum b).contains d.1 &&
      match targets b d.1 with
      | none => true
      | some z => z == d

def Supported (v : Ledger) : Prop :=
  ∀ r i, possible r.val i = false → v r i = 0

def firstQ : Fin 426 := ⟨424, by decide⟩
def secondQ : Fin 426 := ⟨425, by decide⟩
def unit (i : Fin 426) : Vector := fun j => if i = j then 1 else 0
def functional (a b : Rat) (v : Vector) := a*v firstQ + b*v secondQ

theorem excluded :
    (List.range 1204).all (fun r => !possible r firstQ && !possible r secondQ) = true :=
  by decide +kernel

theorem annihilation (v : Ledger) (hv : Supported v) (r : Fin 1204) (a b : Rat) :
    functional a b (v r) = 0 := by
  have h := List.all_eq_true.mp excluded r.val (List.mem_range.mpr r.isLt)
  have he : possible r.val firstQ = false ∧ possible r.val secondQ = false := by
    simpa only [Bool.and_eq_true, Bool.not_eq_true'] using h
  unfold functional
  rw [hv r _ he.1, hv r _ he.2, Rat.mul_zero, Rat.mul_zero, Rat.zero_add]

theorem independent (a b : Rat) :
    functional a b (unit firstQ) = a ∧ functional a b (unit secondQ) = b := by
  have ne : firstQ ≠ secondQ := by decide
  simp only [functional, unit, ne, Ne.symm ne, ite_true, ite_false, Rat.mul_one,
    Rat.mul_zero, Rat.zero_add, Rat.add_zero, and_self]

-- Any rational combination of the 1204 rows misses both coordinates.
def combine (v : Ledger) (terms : List (Rat × Fin 1204)) : Vector :=
  fun i => (terms.map (fun (c,r) => c * v r i)).foldr (· + ·) 0

theorem upper424 (v : Ledger) (hv : Supported v) (terms : List (Rat × Fin 1204)) :
    combine v terms firstQ = 0 ∧ combine v terms secondQ = 0 := by
  induction terms with
  | nil => exact ⟨rfl,rfl⟩
  | cons t ts ih =>
    obtain ⟨c,r⟩ := t
    have h := List.all_eq_true.mp excluded r.val (List.mem_range.mpr r.isLt)
    have he : possible r.val firstQ = false ∧ possible r.val secondQ = false := by
      simpa only [Bool.and_eq_true, Bool.not_eq_true'] using h
    change c*v r firstQ + combine v ts firstQ = 0 ∧ c*v r secondQ + combine v ts secondQ = 0
    rw [hv r _ he.1, hv r _ he.2, ih.1, ih.2, Rat.mul_zero, Rat.zero_add]
    exact ⟨rfl,rfl⟩
end DeepKernelCert.Posted
