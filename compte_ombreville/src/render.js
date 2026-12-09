const {chromium}=require('playwright');const path=require('path');
(async()=>{const b=await chromium.launch();
for(const [k,w,h] of [['logo',1080,1080],['banner',2560,1440],['cover',1080,1920]]){
 const p=await b.newPage({viewport:{width:w,height:h}});
 await p.goto('file://'+path.resolve(__dirname,'page.html')+'#'+k);await p.evaluate(()=>document.fonts.ready);await p.waitForTimeout(300);
 await p.screenshot({path:path.resolve(__dirname,'..',k+'.png')});}
await b.close();})();
