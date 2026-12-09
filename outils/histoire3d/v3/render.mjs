import { chromium } from 'playwright';
import { spawn } from 'child_process';
import fs from 'fs';
const [,, mode, outp, a, b] = process.argv;
const br = await chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
const pg = await br.newPage({ viewport: { width: 540, height: 960 } });
pg.on('console', m => { if (m.type() === 'error') console.log('ERR', m.text()); });
pg.on('pageerror', e => console.log('PAGEERR', e.message));
await pg.goto('http://127.0.0.1:8771/eng/'+(process.env.PAGE||'index.html')+'?s='+(process.env.S||'1'));
await pg.waitForFunction(() => window.READY, null, { timeout: 120000 });
const spec = JSON.parse(fs.readFileSync('../s'+(process.env.S||'1')+'/spec.json'));
if (mode === 'list') {
  for (const f of a.split(',').map(Number)) { const d = await pg.evaluate(f => window.render(f), f); fs.writeFileSync(`${outp}/f${String(f).padStart(5, '0')}.jpg`, Buffer.from(d.split(',')[1], 'base64')); }
} else {
  const N = Math.round(spec.dur * spec.fps); const s = +(a || 0), e = +(b || N);
  const ff = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-c:v', 'mjpeg', '-r', String(spec.fps), '-i', '-', '-c:v', 'libx264', '-preset', 'medium', '-crf', '18', '-pix_fmt', 'yuv420p', outp], { stdio: ['pipe', 'inherit', 'inherit'] });
  const t0 = Date.now();
  for (let f = s; f < e; f++) {
    const d = await pg.evaluate(f => window.render(f), f);
    if (!ff.stdin.write(Buffer.from(d.split(',')[1], 'base64'))) await new Promise(r => ff.stdin.once('drain', r));
    if (f % 60 === 0) console.log(f, '/', e, ((Date.now() - t0) / 1000 / (f - s + 1)).toFixed(2), 's/f');
  }
  ff.stdin.end(); await new Promise(r => ff.on('close', r));
}
await br.close();
