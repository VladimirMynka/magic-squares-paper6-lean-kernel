// Feed the pinned Comps.m on stdin. The original paper's checks run first.
const fs = require("node:fs")
const tex = fs.readFileSync("../../papers/picard-brauer-magic-surfaces/main.tex","utf8")
const script = name => tex.split("[nosearch]{"+name+".cjs}")[1].split("\\end{filecontents*}")[0]
const data = new Function("require",script("meridians").split("function arrange")[0]+"\nreturn data")(require)
process.argv[2]="../picard-brauer-cert/PicardBrauerCert/Picard9of9.lean"
const {groups, original, lines, mask} = new Function("require",script("records")
  .replace("const rec=C.map(parse)","const rec=C.map(parse),original=structuredClone(rec),groups=[]")
  .replace("function orbit(i,ids){","function orbit(i,ids){groups.push([i,ids]);")
  +"\nreturn {groups,original,lines,mask}")(require)
const gridMask=m=>[7,0,5,2,4,6,3,8,1].reduce((z,k,i)=>z+((m>>i&1)<<k),0)
const parity=c=>c.flatMap(l=>l.slice(1).map(t=>gridMask(mask(t)^mask(l[0]))))
const weight=r=>r.toString(2).split("1").length-1
let cs=data(511).cs
let six=cs.filter(({r,L})=>weight(r)==6&&Array.isArray(L))
let four=cs.filter(({r})=>weight(r)==4).map(o=>o.r)
let rows=groups.map(([i,ids],j)=>{
  let terms=parity(original[i-1])
  let signs=ids.map(k=>original[k-1].flatMap(l=>l.slice(1).map(t=>+(t[0]*l[0][0]<0))))
  let bits=terms.map((_,k)=>signs.reduceRight((s,v)=>2n*s+BigInt(v[k]),0n))
  let targets=j<10?[]:six.filter(({L})=>lines[j-10].every((v,k)=>v==L[k])||lines[j-10].every((v,k)=>v==-L[k])).map(o=>o.r)
  return '  ('+i+','+ids.length+',['+terms.map((m,k)=>'('+m+','+bits[k]+')')+'],['+targets+'])'
})
console.log(`namespace DeepKernelCert.Posted
-- Representative, orbit size, (parity difference, column of relative signs), sextic targets.
abbrev Block := Nat × Nat × List (Nat × Nat) × List Nat
def blocks : List Block := [
${rows.join(",\n")}]
def four : List Nat := [${four}]
def remaining : List (List Nat) := [
${original.slice(416).map(c=>"  ["+[...new Set(parity(c))]+"]").join(",\n")}]
end DeepKernelCert.Posted`)
