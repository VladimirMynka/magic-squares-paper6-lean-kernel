import DeepKernelCert.SignedBraid

namespace DeepKernelCert.Meridian
set_option maxHeartbeats 0
set_option maxRecDepth 100000

def endpoints (f : Int → Int → Int → Bool) (pair : Int × Int) :=
  [(-1,pair.1),(1,pair.2)].all fun (j,z) =>
    ([-1,1] : List Int).all fun k => f j z k

def initialIsolation (l r : Nat) :=
  endpoints (fun j z k =>
    let y := z+k
    let m := y*6767
    let s := -67670000+67*y
    let d := -16917500+101*y
    let n := ((bits r).filter (fun i => decide (earlier (initial (grid i)) (y,10000)))).length
    let target := if l == 1 then (if j < 0 then 0 else 6)
      else if l == 2 then (if j < 0 then 1 else 7) else (if j < 0 then 2 else 6)
    k*j*param l r (m,s,d) > 0 && n == target &&
    (if l == 1 then
       let v := if r == 427 then -s else s
       let a := 3*m-2*v-2*d
       let b := 6*(m-v)
       let sig := (m-v)*a*b*(a-b)*(3*a-2*b)*(3*a-b)*(2*a-b)
       if r == 427 then decide (sig > 0) else decide (sig < 0)
     else l != 3 || s*s > 4*d*d)) (bounds l r)

def gapIsolation :=
  endpoints (fun j z k =>
    let x := z+k
    let s := 4*x*6767
    let d := (40000+x)*6767
    let a : Int := 6767^2-67^2+3*101^2
    let b := -67*s+303*d
    let c := 3*d*d-s*s
    let left := (bits 495).filter fun i =>
      let (_,u,v) := grid i
      decide (a*(u*s+v*d) > b*(6767+67*u+101*v))
    (b*b-a*c)*k*j > 0 && left == (if j < 0 then [0,1,2,5] else [5,6,7,8]) &&
    (events 511).all (fun (p,_) =>
      let (u,v) := abscissa p
      decide ((10000*u-z*v).natAbs > v.natAbs))) (-12081,30541)

theorem conicIntervals : initialIsolation 1 238 = true ∧ initialIsolation 1 427 = true ∧
    initialIsolation 2 495 = true ∧ initialIsolation 3 495 = true ∧
    gapIsolation = true := by decide +kernel
end DeepKernelCert.Meridian
