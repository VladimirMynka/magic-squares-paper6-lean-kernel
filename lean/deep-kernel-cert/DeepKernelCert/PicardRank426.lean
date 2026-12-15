import DeepKernelCert.Annihilator
import DeepKernelCert.ConicRecords
import DeepKernelCert.DirectoryChecks
import DeepKernelCert.LineChecks

namespace DeepKernelCert.Posted
set_option maxHeartbeats 0
set_option maxRecDepth 100000

def transverse (r : Nat) :=
  let ids := (List.range 9).filter (fun j => r.testBit j)
  ids.all fun i => ids.all fun j => ids.all fun k =>
    i == j || j == k || i == k || dot grid[i]! (cross grid[j]! grid[k]!) != 0

def repeated :=
  highCurves.filter fun (m,k,_) =>
    highCurves.countP (fun c => c.1 == m && c.2.1 == k) > 1

-- The only repeated (mask,radical) blocks are two axes. Both
-- possible orientations have the same nonzero determinant.
def frameTest :=
  (NS.nodes511.map (fun gs => 1 <<< gs.length)).sum == 256 &&
  1 + NS.curves511.length == 170 &&
  four.all transverse &&
  repeated.length == 12 &&
  [238,427,350,245,413,371].all (fun r => repeated.count (r,0,0) == 2) &&
  ([-2,2] : List Int).all (fun x => (-4)*(-4)-x*x == 12) &&
  basisLabels.length == 170 && basisLabels.eraseDups.length == 170 &&
  basisLabels.drop 168 == [(495,949),(495,950)]

theorem characterFrame : frameTest = true := by decide +kernel

-- A square minor in the normalized character model. For each orbit
-- use the selected rows of its sign columns in the new directions.
-- Earlier columns may contain arbitrary entries. The exceptional
-- identity comes first and the octic conic identity comes last.
def lowerCertificate (extra size : Nat) : Prop :=
  frameTest = true ∧ blocks.all checkDirectory = true ∧
  blocks.all walsh = true ∧ lineTest = true ∧ ledgerTest = true ∧
  parametrizations = true ∧ postedTest = true ∧
  (extra = 0 ∨ extra = 2) ∧ selected.length = 168 ∧ 256 + selected.length + extra = size

theorem selectedCount : selected.length = 168 := by
  have h := postedMinor
  unfold postedTest at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  exact h.1.1.1.1.2

theorem lower424 : lowerCertificate 0 424 :=
  ⟨characterFrame, orbitTranscription, orthogonalBlocks.2, lineEquations,
   curveAssignments, conicEquations, postedMinor, by decide, selectedCount, by rw [selectedCount]⟩

theorem rank424 :
    lowerCertificate 0 424 ∧
    ∀ (v : Ledger), Supported v → ∀ terms,
      combine v terms firstQ = 0 ∧ combine v terms secondQ = 0 :=
  ⟨lower424, upper424⟩

theorem lower426 :
    lowerCertificate 2 426 ∧
    centre [1,1] = [0,0,-4,0,0] ∧ centre [1,-3] = [0,0,12,-96,192] ∧
    ∀ (a b : Rat), functional a b (unit firstQ) = a ∧ functional a b (unit secondQ) = b :=
  ⟨⟨characterFrame, orbitTranscription, orthogonalBlocks.2, lineEquations,
    curveAssignments, conicEquations, postedMinor, by decide, selectedCount, by rw [selectedCount]⟩,
   centreEquations.2.1, centreEquations.2.2, independent⟩
end DeepKernelCert.Posted
