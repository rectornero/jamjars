# Named lane-clash patches. Usage: python3 tools/lane_clash_tune.py N name+name [greybox.html]
import json,subprocess,sys
P={
'cr1':[("deep_graft:2,crowning:2","deep_graft:3,crowning:1")],
'cr4':[("crowning:{n:'Crowning Night',c:3","crowning:{n:'Crowning Night',c:4")],
'rot2':[("rot_bloom:{n:'Rot Bloom',c:3","rot_bloom:{n:'Rot Bloom',c:2")],
'frost3':[("case'frost':foe.g[t.l][t.r].aa-=2","case'frost':foe.g[t.l][t.r].aa-=3")],
'moss9':[("sow_moss:{n:'Moss',c:2,b:'grim',sp:1,a:2,h:8","sow_moss:{n:'Moss',c:2,b:'grim',sp:1,a:2,h:9")],
'nsh4':[("sow_nightshade:{n:'Nightshade',c:2,b:'grim',sp:1,a:3,h:3","sow_nightshade:{n:'Nightshade',c:2,b:'grim',sp:1,a:3,h:4")],
'snow2':[("if(f)f.aa-=1}}","if(f)f.aa-=2}}")],
'rotfull':[("if(foe.rot&&f.poi){f.h=Math.ceil(f.h/2);f.a=Math.floor(f.a/2)}","if(foe.rot&&f.poi){f.h=Math.ceil(f.h/2);f.a=Math.floor(f.a/2)}else if(foe.rot){f.a=Math.max(0,f.a-1)}")],
'uprootcol':[("case'uproot':fo(p=>!p.fl&&p.st<=1)","case'uproot':fo(p=>!p.fl&&p.st<=2)")],
'hymn':[("n=Math.floor(n/2)","n=Math.ceil(n/2)")],
'daisy5':[("sow_daisy:{n:'Daisy',c:1,b:'epic',sp:1,a:1,h:4","sow_daisy:{n:'Daisy',c:1,b:'epic',sp:1,a:1,h:5")],
'sb2':[("seed_burst:{n:'Seed Burst',c:3","seed_burst:{n:'Seed Burst',c:2")],
'rose':[("if(k!=r&&s.g[l][k]&&!s.g[l][k].fl)a+=1","if(k!=r&&s.g[l][k])a+=1")],
'harm2':[("harmony:{n:'Harmony',c:1","harmony:{n:'Harmony',c:0")],
'gc2':[("grand_chorus:{n:'Grand Chorus',c:3","grand_chorus:{n:'Grand Chorus',c:2")],
'fly3':[("sow_flytrap:{n:'Flytrap',c:2,b:'epic',sp:1,a:3,h:2","sow_flytrap:{n:'Flytrap',c:2,b:'epic',sp:1,a:3,h:3")],
'ogwin':[("X.some(x=>x.u==ap[k].u))og[k]=1})}","X.some(x=>x.u==ap[k].u)&&f.res==k)og[k]=1})}")],
}
names=sys.argv[2].split('+') if sys.argv[2]!='base' else []
pl=[list(p) for n in names for p in P[n]]
print('==',sys.argv[2]);sys.stdout.flush()
subprocess.run(['node',__import__('os').path.join(__import__('os').path.dirname(__file__),'lane_clash_sim.js'),sys.argv[3] if len(sys.argv)>3 else 'g.js',sys.argv[1],json.dumps(pl)])
