const fs=require('node:fs')
const base='DeepKernelCert/'
const pre='namespace DeepKernelCert.NS\nset_option maxHeartbeats 0\nset_option maxRecDepth 100000\n'
const imports=['import DeepKernelCert.RawOps']
const facts=[]
for(let i=0;i<4;i++){
  const name='RawPart'+i
  const label='rawPart'+i
  const expr='divisible 64 ((raw511.drop '+(96*i)+').take '+(i==3?138:96)+') x511 = true'
  facts.push(expr)
  imports.push('import DeepKernelCert.'+name)
  fs.writeFileSync(base+name+'.lean',imports[0]+'\n'+pre+'theorem '+label+' : '+expr+' := by decide +kernel\nend DeepKernelCert.NS\n')
}
console.log(imports.join('\n')+'\n'+pre)
console.log('theorem hermite511 :\n    raw511.length = 426 ∧ x511.length = 426 ∧\n    (raw511.zipIdx.map fun (r,i) => (r >>> (16*i))%65536).prod = 1 <<< 596 ∧\n    raw511.zipIdx.all (fun (r,i) => r >>> (16*426) == 0 && r % (1 <<< (16*i)) == 0) = true ∧\n    '+facts.join(' ∧\n    ')+' :=\n  ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,\n   rawPart0, rawPart1, rawPart2, rawPart3⟩')
console.log('end DeepKernelCert.NS')
const small=[imports[0],pre]
for(let [,m,a,i] of fs.readFileSync(base+'DualChecks.lean','utf8').matchAll(/theorem dual(\d+) : dualCheck \d+ (\d+) (\d+)/g)){
  if(m!='511')small.push('theorem hermite'+m+' : sameHermite '+a+' '+i+' raw'+m+' x'+m+' = true := by decide +kernel')
}
fs.writeFileSync(base+'HermiteSmall.lean',small.concat('end DeepKernelCert.NS','').join('\n'))
