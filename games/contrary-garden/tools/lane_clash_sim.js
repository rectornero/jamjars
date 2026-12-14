// Headless sim for the lane-clash greybox. Usage: node tools/lane_clash_sim.js <greybox script .js or .html> <matches per pair> '[["old","new"],...]'
const fs=require('fs');let src=fs.readFileSync(process.argv[2],'utf8');{const m=[...src.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(x=>x[1]).find(x=>x.includes('__T'));if(m)src=m}
const patches=JSON.parse(process.argv[4]||'[]');
for(const [a,b] of patches){const n=src.split(a).length-1;if(n!==1){console.error('patch matches '+n+': '+a);process.exit(1)}src=src.replace(a,b)}
const el=()=>new Proxy(function(){},{get:(t,k)=>k==='style'?{}:el(),set:()=>true,apply:()=>el()});
global.document=el();global.window={};global.addEventListener=()=>{};global.requestAnimationFrame=()=>{};global.setTimeout=()=>{};
try{eval(src)}catch(e){}
const r=window.__T.simAll(+process.argv[3]||300);
const B=['doom','pit','epic','grim'];let line='';
for(const a of B){let w=0,l=0;const row=[];for(const b of B){const x=r[a+'-'+b];w+=x.win;l+=x.loss;row.push(b+' '+x.win+'/'+x.loss)}
 console.log(a.padEnd(5),'avg',(w/4).toFixed(0)+'/'+(l/4).toFixed(0),'|',row.join('  '),'| god',r[a+'-pit'].god,'og',(B.reduce((t,b)=>t+r[a+'-'+b].overgod,0)/4).toFixed(1),'combo',(B.reduce((t,b)=>t+r[a+'-'+b].combo,0)/4).toFixed(0),'cw',(B.reduce((t,b)=>t+r[a+'-'+b].comboWin,0)/4).toFixed(0))}
