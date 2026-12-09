const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();
for(const [m,w,h] of [['banner',2560,1440],['cover',1080,1920],['wordmark',1600,400]]){
 const p=await b.newPage({viewport:{width:w,height:h}});await p.goto(`http://localhost:8765/overlay.html?mode=${m}`);
 await p.waitForFunction(()=>window.DONE);await p.waitForTimeout(200);
 if(m==='wordmark') await p.locator('body > div').screenshot({path:'final_wordmark.png',omitBackground:true});
 else await p.screenshot({path:`final_${m}.png`});}
await b.close();})();
