// Extract splitting data only. The matrices are assembled in Lean.
const fs=require('node:fs')
const tex=fs.readFileSync('../../papers/picard-brauer-magic-surfaces/main.tex','utf8')
const script=tex.split('[nosearch]{meridians.cjs}')[1].split('function arrange')[0]
const {masks,data}=new Function('require',script+'\nreturn {masks,data}')(require)
console.log('namespace DeepKernelCert.NS')
for(const T of masks){
  const {cs,ns}=data(T)
  console.log('def curves'+T+' : List (Nat × Nat × Nat) := [\n'+
    cs.map(({r,k,L})=>'('+r+','+k+','+(Array.isArray(L)?0:L)+')').join(',')+']')
  console.log('def nodes'+T+' : List (List Nat) := ['+ns.map(o=>'['+o.g+']').join(',')+']')
}
console.log('end DeepKernelCert.NS')
