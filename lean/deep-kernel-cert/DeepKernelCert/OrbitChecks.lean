import DeepKernelCert.RecordData
namespace DeepKernelCert.Posted
set_option maxHeartbeats 0
set_option maxRecDepth 100000

-- Normalize the initial sign of each column away. Simultaneous XOR
-- generates both the deck character and its values on posted translates.
def extendRows (n : Nat) (rs : List (Nat × Nat)) (p : Nat × Nat) :=
  let v := if p.2%2 == 0 then p.2 else p.2 ^^^ ((1 <<< n)-1)
  if rs.contains (p.1,v) then rs else
    rs ++ rs.map fun (m,w) => (m ^^^ p.1,w ^^^ v)

def rows (b : Block) := b.2.2.1.foldl (extendRows b.2.1) [(0,0)]
def weight (n v : Nat) := (List.range n).countP fun i => v.testBit i
def spectrum (b : Block) := (rows b).map Prod.fst

-- In an XOR-closed family, balance of each nontrivial sign row
-- checks every off-diagonal entry of the Walsh Gram matrix.
def walsh (b : Block) :=
  let n := b.2.1
  let rs := rows b
  rs.length == n && (spectrum b).eraseDups.length == n &&
  rs.all (fun (m,v) => v < 1 <<< n && (m == 0 || 2*weight n v == n)) &&
  b.2.2.2.all (fun r => weight 9 r == 6 && (spectrum b).contains r)

def sextic := blocks.flatMap fun b => b.2.2.2.map fun m => (b.1,m)
def allowed := blocks.flatMap spectrum
def outside (ms : List Nat) := (ms.foldl (· ||| ·) 0 &&& 495) != 495

theorem orthogonalBlocks : blocks.length = 43 ∧ blocks.all walsh = true := by decide +kernel

theorem upperSupport :
    ((blocks.drop 10).map fun b => b.2.1).sum = 416 ∧
    ((blocks.drop 10).filter (fun b => (spectrum b).contains 495)).map Prod.fst = [305] ∧
    remaining.length = 532 ∧ remaining.all outside = true := by decide +kernel

def projected := [0] ++ four ++ sextic.map Prod.snd ++ [427,238,495]
theorem lowerSupport :
    four.eraseDups.length = 78 ∧ four.length = 78 ∧
    four.all (fun r => weight 9 r == 4 && allowed.contains r) = true ∧
    sextic.eraseDups.length = 86 ∧ sextic.length = 86 ∧
    (spectrum blocks[8]!).contains 427 = true ∧
    (spectrum blocks[9]!).contains 238 = true ∧
    (spectrum blocks[28]!).contains 495 = true := by decide +kernel

-- The two last coordinates are precisely the two octic conic directions.
def coordinateLabels := (List.range 256).map (fun i => (0,i)) ++
  [(1,0)] ++ four.map (fun m => (m,0)) ++ sextic.map Prod.swap ++
  [(427,473),(238,769),(495,305),(495,949),(495,950)]
theorem coordinateRanks :
    256 + projected.length = 424 ∧
    coordinateLabels.eraseDups.length = 426 ∧ coordinateLabels.length = 426 ∧
    (coordinateLabels.take 424).filter (fun p => p.1 == 495) = [(495,305)] := by
  decide +kernel
end DeepKernelCert.Posted
