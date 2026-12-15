const fs=require('node:fs')
const tex=fs.readFileSync('../../papers/picard-brauer-magic-surfaces/main.tex','utf8')
let script=tex.split('[nosearch]{meridians.cjs}')[1].split('\n}\nisolate()')[0]+'\n}'
script=script.replace('let C=cs.map','let R=[],base=[];let C=cs.map')
 .replace('let row=new Uint16Array(n)','if(!s)base.push(l);let row=new Uint16Array(n)')
 .replace('insert(B,row)','R.push(row.slice());insert(B,row)')
 .replace('return {G,H,sn,n:n-r0}', 'return {G,H,sn,n:n-r0,r0,idx,N,v,m,R,C,ev,sheets,a,B,base,ex}')
const {masks,lattice,data,dot,range}=new Function('require',script+'\nreturn {masks,lattice,data,dot,range}')(require)
const pack=(r,b)=>r.reduceRight((s,v)=>(s<<BigInt(b))+BigInt(v),0n)
function prep(T){
 const {sn:latticeSn,r0,n,m,R,N,a,B,C,v,idx,base,sheets,ex}=lattice(T)
 const den=2**Math.max(...latticeSn), h=B.slice(r0).map(r=>Array.from(r.slice(r0)))
 for(let j=0;j<n;j++)for(let i=0;i<j;i++){
   const k=Math.round(h[i][j]/h[j][j]); for(let l=j;l<n;l++)h[i][l]=(h[i][l]-k*h[j][l])%65536
 }
 const x=h.map((r,j)=>{let v=range(n).map(()=>0);for(let i=j;i>=0;i--)v[i]=((i==j?den:0)-dot(h[i],v))/h[i][i];return v})
 const X=range(n).map(i=>pack(x.map(r=>r[i]&(2*den-1)),24))
 const mask=pack(range(n).map(()=>2*den-1),24)
 const Y=Array(r0)
 for(let i=r0-1;i>=0;i--){
  let row=B[i], z=0n
  for(let j=i+1;j<r0+n;j++)if(row[j])z+=BigInt((-row[j])&(den-1))*(j<r0?Y[j]:X[j-r0])
  Y[i]=z&mask
 }
 const U=Y.concat(X)
 let D=R.map((r,j)=>{
  let w=0n
  for(let i=0;i<r.length;i++)if(r[i])w+=BigInt(r[i]&(den*2-1))*U[i]
  w&=mask
  let z=0n
  for(let i=n-1;i>=0;i--){
   let k=Number(w>>BigInt(24*i)&255n)
   if(k%den)throw Error('not integral')
   z=z*2n+BigInt(k/den)
  }
  let f=0n
  for(let [i,u,c] of base[Math.floor(j/m)])if(c&1){
    let s=u^sheets[j%m], t=s^(1<<i)
    if(t>sheets.at(-1))t^=T
    for(let b of [s,t]) f^=1n<<BigInt(m*a.indexOf(i)+sheets.indexOf(b))
  }
  return (z<<BigInt(m*a.length))|f
 })
 return {r0,n,m,N,a,B,C,v,idx,base,sheets,ex,den,X,Y,D}
}
const hex=x=>'0x'+x.toString(16)
const list=r=>'['+r.join(',')+']'
for(const T of process.argv.slice(2).map(Number)){
 const {D,r0,n,m,a,base,sheets,idx,den,Y,N,ex,C}=prep(T)
 const rows=[],u=[],l=[]
 let p=[],ids=range(N).map(()=>[]),count=0
 for(let [id,r] of D.entries()){
  const orig=r
  let deps=0n
  while(r){
   let j=(r&-r).toString(2).length-1
   if(!p[j]){p[j]=[r,count];rows.push(hex(orig));u.push(hex(r));l.push(deps);ids[Math.floor(id/m)].push(id%m);count++;break}
   r^=p[j][0];deps|=1n<<BigInt(p[j][1])
  }
  if(count==n+r0)break
 }
 if(count!=n+r0)throw Error('singular')
 if(T===511)binary(rows,u,l)
 const z=Y.map(row=>hex(pack(range(n).map(i=>(row>>BigInt(24*i))&255n),16)))
 const ys=a.map(i=>list(sheets.map(s=>idx[i][s]>0?z[idx[i][s]-1]:0)))
 const rels=base.map((l,j)=>{
   const A=l.map(([i,u,f])=>16*(a.indexOf(i)*m+sheets.indexOf(u))+8+f)
   const V=[+(j===0),...C.map(c=>c[j])]
   const B=V.flatMap((f,k)=>f?[16*k+8+f]:[])
   const E=ex[j]?sheets.map(ex[j]):[]
   return '('+[A,B,E,ids[j]].map(list).join(',')+')'
 })
 fs.writeFileSync('DeepKernelCert/Meridian'+T+'.lean',`import DeepKernelCert.${T===511?"FullOps":"MeridianOps"}
namespace DeepKernelCert.Meridian
set_option maxHeartbeats 0
set_option maxRecDepth 100000

def relations${T} : List Relation := [
${rels.join(',\n')}]
def lifts${T} : List (List Nat) := [
${ys.join(',\n')}]
def test${T} := ${T===511?"fullPresentation":`check ${T} ${den} NS.curves${T} NS.x${T}`} relations${T} lifts${T}

theorem reduction${T} : test${T} = true := by decide +kernel
end DeepKernelCert.Meridian
`)
}

// Recover U = S D from the dependency trace. The kernel checks the
// resulting transformation directly and does not require the trace.
function binary(rows,u,l){
let basis=[],s=Array(u.length).fill(0n)
l.forEach((v,i)=>{
 let w=1n<<BigInt(i)
 for(let [j,c] of [...BigInt(v).toString(2)].reverse().entries())if(c=='1')w^=basis[j]
 basis.push(w)
 for(let [j,c] of [...w.toString(2)].reverse().entries())if(c=='1')s[j]|=1n<<BigInt(i)
})
const list=r=>'[\n'+r.join(',\n')+']'
fs.writeFileSync('DeepKernelCert/BinaryData.lean',`namespace DeepKernelCert.Meridian
def selected511 : List Nat := ${list(rows)}
def transform511 : List Nat := ${list(s.map(v=>'0x'+v.toString(16)))}
def pivots511 : List Nat := ${list(u)}
end DeepKernelCert.Meridian
`)
}
