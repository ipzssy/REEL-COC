const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
const jobs=process.argv.slice(2).map(s=>s.split(':'));
for(const [m,w,h] of jobs){const p=await b.newPage({viewport:{width:+w,height:+h}});
 p.on('console',x=>console.log(m,x.text()));p.on('pageerror',e=>console.log(m,'ERR',e.message));
 await p.goto(`http://localhost:8765/${process.env.PAGE||"scene.html"}?mode=${m}&w=${w}&h=${h}`);
 await p.waitForFunction(()=>window.DONE,null,{timeout:180000});
 await p.locator('canvas').screenshot({path:`out_${m}.png`});console.log('ok',m);}
await b.close();})();
