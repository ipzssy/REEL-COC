import { chromium } from 'playwright';
import fs from 'fs';
const S = process.env.S || '1', out = process.argv[2], only = process.argv[3];
const br = await chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
const pg = await br.newPage();
pg.on('console', m => { if (m.type() === 'error') console.log('ERR', m.text()); }); pg.on('pageerror', e => console.log('PAGEERR', e.message));
await pg.goto('http://127.0.0.1:8771/eng/'+(process.env.PAGE||'index.html')+'?s=' + S);
await pg.waitForFunction(() => window.READY, null, { timeout: 180000 });
const st = await pg.evaluate(() => window.SHOT_STARTS); const dur = JSON.parse(fs.readFileSync('../s' + S + '/spec.json')).dur;
fs.mkdirSync(out, { recursive: true });
console.log('shots', st.length);
for (let i = 0; i < st.length; i++) { if (only && !only.split(',').includes(String(i))) continue; const e = i + 1 < st.length ? st[i + 1] : dur; const f = Math.round(((st[i] + e) / 2) * 30);
  const d = await pg.evaluate(f => window.render(f), f); fs.writeFileSync(`${out}/s${String(i).padStart(2, '0')}.jpg`, Buffer.from(d.split(',')[1], 'base64')); }
await br.close();
