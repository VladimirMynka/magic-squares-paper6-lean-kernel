// Retain every 16-bit word from the paper's post-elimination H.
const fs=require('node:fs')
const tex=fs.readFileSync('../../papers/picard-brauer-magic-surfaces/main.tex','utf8')
const script=tex.split('[nosearch]{meridians.cjs}')[1].split('\n}\nisolate()')[0]+'\n}'
const {masks,lattice}=new Function('require',script+'\nreturn {masks,lattice}')(require)
console.log('namespace DeepKernelCert.NS')
for(const m of masks){
  const {H}=lattice(m)
  const rows=H.map(r=>'0x'+r.reduceRight((s,v)=>(s<<16n)+BigInt(v),0n).toString(16))
  console.log('def raw'+m+' : List Nat := [\n'+rows.join(',\n')+']')
}
console.log('end DeepKernelCert.NS')
