// Rival level sim for the lane-clash greybox (run from a dir with g.js = extracted script). Usage: node lane_clash_levels.js '{"dw":-1,"blunder":0,"first":1,"hand":-1}' 1500
const fs=require('fs');let src=fs.readFileSync('g.js','utf8').replace(/<\/?script>/g,'');
const P=[["deep_graft:2,crowning:2","deep_graft:3,crowning:1"],["if(foe.rot&&f.poi){f.h=Math.ceil(f.h/2);f.a=Math.floor(f.a/2)}","if(foe.rot&&f.poi){f.h=Math.ceil(f.h/2);f.a=Math.floor(f.a/2)}else if(foe.rot){f.a=Math.max(0,f.a-1)}"],["case'uproot':fo(p=>!p.fl&&p.st<=1)","case'uproot':fo(p=>!p.fl&&p.st<=2)"],["sow_daisy:{n:'Daisy',c:1,b:'epic',sp:1,a:1,h:4","sow_daisy:{n:'Daisy',c:1,b:'epic',sp:1,a:1,h:5"],["if(k!=r&&s.g[l][k]&&!s.g[l][k].fl)a+=1","if(k!=r&&s.g[l][k])a+=1"],
// knobs: global LV={dw,blunder,first,hand}
["S.me.w=w+S.carry[0];S.ri.w=w+S.carry[1];if(t>1)","S.me.w=w+S.carry[0];S.ri.w=Math.max(0,w+S.carry[1]+LV.dw);if(t>1)"],
["const order=t<4?(first?[0,1]:[1,0]):(first?[1,0]:[0,1]);","const order=LV.first==1?[1,0]:LV.first==0?[0,1]:t<4?(first?[0,1]:[1,0]):(first?[1,0]:[0,1]);"],
["for(const t of T){let v=value(s,f,id,t);","for(const t of T){let v=value(s,f,id,t);if(s===S.ri&&LV.blunder&&v>0)v+=rnd()*LV.blunder;"],
["draw(S.me,5);draw(S.ri,5);const st=","draw(S.me,5);draw(S.ri,5+LV.hand);const st="]];
for(const[a,b]of P){if(src.split(a).length!=2){console.error('miss',a);process.exit(1)}src=src.replace(a,b)}
const el=()=>new Proxy(function(){},{get:(t,k)=>k==='style'?{}:el(),set:()=>true,apply:()=>el()});
global.document=el();global.window={};
global.LV=JSON.parse(process.argv[2]);const n=+process.argv[3]||500;
try{eval(src)}catch(e){}
const B=['doom','pit','epic','grim'];let w=0,tot=0;const per={};
for(const a of B){let wa=0;for(const b of B){for(let i=0;i<n;i++){const r=window.__T.simMatch(a,b,i%2==0);if(r.win==0)wa++;else if(r.win==2)wa+=0.5}}per[a]=(wa/n/4*100).toFixed(0);w+=wa;tot+=n*4}
console.log(process.argv[2].padEnd(46),'player',(w/tot*100).toFixed(1)+'%',JSON.stringify(per));
