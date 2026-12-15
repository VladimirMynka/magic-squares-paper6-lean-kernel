const masks=[511,495,383,510,382,351,367,319,381,506,494,254]
const scales=[64,32,32,32,16,16,16,16,16,16,32,32]
const dims=[3,3,1,2,1,0,1,0,0,1,2,1]
const rho=[222,82,86,86,30,32,31,32,33,32,30,36]
const goal=process.argv[2]
console.log('import DeepKernelCert.'+goal+'\nnamespace DeepKernelCert.NS\nset_option maxHeartbeats 0\nset_option maxRecDepth 100000')
masks.forEach((m,i)=>{
  if(goal=='Cohomology' && ((process.argv[3]=='full')!=(m==511)))return
  let args=m+' '+scales[i]+' curves'+m+' '
  let check=goal=='Gram'?'integral '+args+'x'+m:'cohomology '+args+'nodes'+m+' h'+m+' x'+m+' '+rho[i]+' '+dims[i]
  console.log('theorem '+goal.toLowerCase()+m+' : '+check+' = true := by decide +kernel')
})
console.log('end DeepKernelCert.NS')
