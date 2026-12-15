console.log("import DeepKernelCert.Isolation\nimport DeepKernelCert.SignedChecks")
console.log("import DeepKernelCert.FreeBraidChecks")
console.log("import DeepKernelCert.MeridianReduction")
const fs=require('node:fs')
let types={}
for (let name of ['DualChecks','Hermite','HermiteSmall','GramChecks','Cohomology511','CohomologyChecks']){
  console.log('import DeepKernelCert.'+name)
  for(let [,key,type] of fs.readFileSync('DeepKernelCert/'+name+'.lean','utf8').matchAll(/^theorem (\w+) : ([^\n]+) := by decide/gm))types[key]=type
}
types.hermite511='('+fs.readFileSync('DeepKernelCert/Hermite.lean','utf8').split('theorem hermite511 :')[1].split(' :=')[0].trim()+')'
console.log('\nnamespace DeepKernelCert.NS')
const masks=[511,495,383,510,382,351,367,319,381,506,494,254]
const keys=masks.flatMap(m=>['dual','hermite','gram','cohomology'].map(k=>k+m))
console.log('theorem allMasks :\n    '+keys.map(k=>types[k]).join(' ∧\n    ')+' :=\n  ⟨'+keys.join(',\n   ')+'⟩\nend DeepKernelCert.NS')
