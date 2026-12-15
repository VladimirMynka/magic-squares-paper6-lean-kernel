// Extract splitting data only. The matrices are assembled in Lean.
const fs=require('node:fs')
const tex=fs.readFileSync('../../papers/picard-brauer-magic-surfaces/main.tex','utf8')
const script=tex.split('[nosearch]{meridians.cjs}')[1].split('function arrange')[0]
const {masks,data}=new Function('require',script+'\nreturn {masks,data}')(require)
console.log('namespace DeepKernelCert.Meridian')
console.log('def planes : List (Int × Int × Int) := [')
console.log(data(511).cs.map(({L})=>Array.isArray(L)?'('+L+')':'(0,0,0)').join(',\n')+']')
console.log('end DeepKernelCert.Meridian')
