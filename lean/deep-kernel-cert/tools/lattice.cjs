// Rebuild the input lattice from the paper. All emitted rows are untrusted.
const fs=require('node:fs')
const tex=fs.readFileSync('../../papers/picard-brauer-magic-surfaces/main.tex','utf8')
const script=tex.split('[nosearch]{meridians.cjs}')[1].split('\n}\nisolate()')[0]+'\n}'
const {masks,lattice,data,dot,range}=new Function('require',script+'\nreturn {masks,lattice,data,dot,range}')(require)
const pack=(r,b)=>'0x'+r.reduceRight((s,v)=>(s<<BigInt(b))+BigInt(v),0n).toString(16)
console.log('namespace DeepKernelCert.NS')
for(const T of masks){
  const {H,G,sn,n}=lattice(T), {cs,ns}=data(T),a=2**Math.max(...sn)
  const h=H.map(r=>Array.from(r))
  // Center upper triangular entries by row operations over Z/65536.
  for(let j=0;j<n;j++)for(let i=0;i<j;i++){
    const k=Math.round(h[i][j]/h[j][j])
    for(let l=j;l<n;l++)h[i][l]=(h[i][l]-k*h[j][l])%65536
  }
  const x=h.map((r,j)=>{
    let v=range(n).map(()=>0)
    for(let i=j;i>=0;i--)v[i]=((i==j?a:0)-dot(h[i],v))/h[i][i]
    return v
  })
  const transpose=r=>range(n).map(i=>r.map(v=>v[i]))
  const sparse=r=>pack(r.flatMap((v,i)=>v?[i*128+64+v]:[]),16)
  const dense=r=>pack(r.map(v=>v+8192),32)
  console.log('def h'+T+' : List Nat := [\n'+h.map(sparse).join(',\n')+']')
  console.log('def x'+T+' : List Nat := [\n'+transpose(x).map(dense).join(',\n')+']')
}
console.log('end DeepKernelCert.NS')
