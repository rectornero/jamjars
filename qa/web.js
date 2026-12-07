const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch({args:['--use-gl=swiftshader','--enable-unsafe-swiftshader','--autoplay-policy=no-user-gesture-required']});
  for (const name of process.argv.slice(2)) {
    const p = await b.newPage({viewport:{width:1280,height:720}});
    const errs = []; const logs = [];
    p.on('console', m => { const t=m.text(); if (m.type()==='error' || /ERROR|SCRIPT/.test(t)) errs.push(t.slice(0,200)); else logs.push(t.slice(0,120)); });
    p.on('pageerror', e => errs.push('PAGEERROR '+String(e).slice(0,200)));
    const t0 = Date.now();
    await p.goto(`http://localhost:8765/${name}/index.html`);
    let ok=false;
    for (let i=0;i<90;i++){ await p.waitForTimeout(1000); const st = await p.evaluate(()=>{const s=document.querySelector('#status'); return s? getComputedStyle(s).display+'|'+(s.innerText||''):'none'}); if (st.startsWith('none')){ok=true;break;} }
    const load = (Date.now()-t0)/1000;
    await p.waitForTimeout(2500);
    await p.screenshot({path:`/tmp/web-${name}-title.png`});
    // click centre, press keys, click around
    await p.mouse.click(640,360); await p.waitForTimeout(500);
    for (const k of ['Enter','Space','ArrowRight','ArrowDown','Escape','Enter','KeyN','Escape','KeyH','ArrowUp','KeyZ','Escape']) { await p.keyboard.press(k); await p.waitForTimeout(250); }
    for (let i=0;i<40;i++){ await p.mouse.click(100+Math.random()*1080, 80+Math.random()*560); await p.waitForTimeout(150); }
    await p.screenshot({path:`/tmp/web-${name}-after.png`});
    // reload: does the save (IndexedDB user://) persist?
    await p.reload(); await p.waitForTimeout(8000);
    await p.screenshot({path:`/tmp/web-${name}-reload.png`});
    console.log(JSON.stringify({name, loaded: ok, load_s: load, errors: [...new Set(errs)].slice(0,15), nerr: errs.length}));
    await p.close();
  }
  await b.close();
})();
