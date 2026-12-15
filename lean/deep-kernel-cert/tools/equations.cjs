// Feed the exact pinned file on stdin. The output encodes every
// ordered equation up to independently multiplying equations by -1.
const fs=require('node:fs')
const tex=fs.readFileSync('../../papers/picard-brauer-magic-surfaces/main.tex','utf8')
const source=tex.split('[nosearch]{records.cjs}')[1].replace(/const lean=.*/,'').split('const M=JSON')[0]
const rec=new Function('require',source+'\nreturn rec')(require)
const lines=JSON.parse(tex.split('const lines=[[0,1,0]')[1].split('let i=1')[0].replace(/^/,'[[0,1,0]'))
const dict=[], rows=rec.map(c=>{
  const key=JSON.stringify(c.map(l=>l.map(([a,b,x])=>[Math.abs(a),b,x])))
  if(!dict.includes(key))dict.push(key)
  const signs=c.flatMap(l=>l.slice(1).map(t=>+(t[0]*l[0][0]<0)))
  if(signs.length>40||dict.length>256)throw Error('overflow')
  return signs.reduceRight((s,v)=>2n*s+BigInt(v),0n)*256n+BigInt(dict.indexOf(key))
})
const terms=l=>'['+l.map(([a,b,x])=>'('+a+','+b+',['+x+'])').join(',')+']'
console.log(`namespace DeepKernelCert.Posted
abbrev Term := Int × Nat × List Nat
abbrev Equation := List Term
abbrev Vec := Int × Int × Int
def templates : List (List Equation) := [
${dict.map(key=>'  ['+JSON.parse(key).map(terms).join(',')+']').join(',\n')}]
-- 48 bits per record, 8 low bits for the absolute template and
-- one sign for each noninitial monomial in equation order.
def directory : Nat := 0x${rows.reduceRight((s,v)=>(s<<48n)+v,0n).toString(16)}
def lineList : List Vec := [${lines.map(l=>'('+l+')')}]
end DeepKernelCert.Posted`)
