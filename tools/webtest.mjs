// Webversion in einem eigenen unsichtbaren Edge pruefen, mit echten Touch-Ereignissen ueber das DevTools-Protokoll
import { spawn } from 'node:child_process'; import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path';
const prof = fs.mkdtempSync(path.join(os.tmpdir(), 'cc-web-'));
const url = process.argv[2] || 'http://127.0.0.1:8123/';
const p = spawn('C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', ['--headless=new', '--remote-debugging-port=9333', '--user-data-dir=' + prof, '--window-size=844,390', '--use-angle=d3d11', '--enable-gpu', '--ignore-gpu-blocklist', '--no-first-run', 'about:blank'], { stdio: 'ignore' });
const W = ms => new Promise(r => setTimeout(r, ms));
let t; for (let i = 0; i < 40 && !t; i++) { await W(300); try { t = (await (await fetch('http://127.0.0.1:9333/json')).json()).find(x => x.type == 'page') } catch { } }
const ws = new WebSocket(t.webSocketDebuggerUrl); await new Promise(r => ws.onopen = r);
let id = 0; const w = {}; const log = [];
ws.onmessage = e => { const m = JSON.parse(e.data); if (m.id) { w[m.id]?.(m.result ?? m.error); delete w[m.id] } else if (m.method == 'Runtime.consoleAPICalled' && m.params.type != 'log') log.push(m.params.args.map(a => a.value ?? a.description).join(' ').slice(0, 200)) };
const C = (method, params = {}) => new Promise(r => { w[++id] = r; ws.send(JSON.stringify({ id, method, params })) });
const J = async s => (await C('Runtime.evaluate', { expression: s, awaitPromise: true, returnByValue: true })).result?.value;
await C('Runtime.enable'); await C('Page.enable');
await C('Emulation.setDeviceMetricsOverride', { width: 844, height: 390, deviceScaleFactor: 2, mobile: true, screenWidth: 844, screenHeight: 390 });
await C('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 5 });
await C('Page.navigate', { url });
const foto = async n => { const r = await C('Page.captureScreenshot', { format: 'png' }); if (r.data) fs.writeFileSync(`.tmp/web_${n}.png`, Buffer.from(r.data, 'base64')) };
const F = {}; const T = (type, i, x, y) => { if (type == 'touchEnd') delete F[i]; else F[i] = { x, y, id: i }; return C('Input.dispatchTouchEvent', { type, touchPoints: Object.values(F) }) };
const tipp = async (x, y) => { await T('touchStart', 1, x, y); await W(200); await T('touchEnd', 1); await W(300) };
const bilder = async s => J(`new Promise(r=>{let n=0,a=performance.now();(function f(){n++;performance.now()-a<${s * 1000}?requestAnimationFrame(f):r(n/${s})})()})`);
await W(6000); await foto('start');
const a = Date.now(); let da = 0;
for (let i = 0; i < 100; i++) { const v = await Promise.race([bilder(2), W(60000).then(() => 0)]); const s = await J('window.ccStand'); if (s == 2 && v > 3 && ++da >= 4) break; if (v <= 3) da = 0; }
console.log('Aufbau fertig nach', Math.round((Date.now() - a) / 1000), 's');
await foto('spiel1'); await tipp(422, 120); await W(4000);
console.log('Bilder je s', (await bilder(6)).toFixed(1)); await foto('spiel2');
// laufen und umsehen zugleich
await T('touchStart', 2, 105, 285); for (let i = 1; i <= 8; i++) { await T('touchMove', 2, 105, 285 - i * 6); await W(40) }
await T('touchStart', 3, 560, 150); for (let i = 1; i <= 12; i++) { await T('touchMove', 3, 560 - i * 8, 150); await W(40) } await T('touchEnd', 3);
await W(1800); await foto('laufen'); await T('touchEnd', 2); await W(1500);
const k = (await J('innerHeight')) / 720 * 1.3; // Bildeinheit in CSS-Pixeln
await tipp(128 * k, 46 * k); await W(6000); await foto('figur');
await tipp(422, 200); await W(3000); await foto('figur2');
console.log('Fehler:', [...new Set(log)].slice(0, 12).join('\n  '));
ws.close(); p.kill(); await W(800); try { fs.rmSync(prof, { recursive: true, force: true }) } catch { }
