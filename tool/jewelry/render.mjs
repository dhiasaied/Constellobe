// Renders every piece, its turntable sheet and the gift box to assets/.
// Usage: node render.mjs <node_modules with three and playwright-core> [finish ...]
import http from 'node:http';import fs from 'node:fs';import path from 'node:path';import {createRequire} from 'node:module';import {fileURLToPath} from 'node:url';
const here=path.dirname(fileURLToPath(import.meta.url)),nm=path.resolve(process.argv[2]);
const fins=process.argv.length>3?process.argv.slice(3):['silver','vermeil','smoke'];
const {chromium}=createRequire(path.join(nm,'x.js'))('playwright-core');
const srv=http.createServer((q,s)=>{const f=q.url==='/'?path.join(here,'studio.html'):path.join(nm,path.normalize(q.url));
  if(!fs.existsSync(f)){s.writeHead(404).end();return}s.writeHead(200,{'content-type':f.endsWith('.html')?'text/html':'text/javascript'});fs.createReadStream(f).pipe(s)}).listen(0,'127.0.0.1');
await new Promise(r=>srv.once('listening',r));
const b=await chromium.launch({channel:process.env.PW_CHANNEL||'chrome',args:['--use-angle=d3d11','--enable-gpu']});
const p=await b.newPage();p.on('console',m=>console.log(m.text()));p.on('pageerror',e=>console.log('ERR',e.message));
await p.goto(`http://127.0.0.1:${srv.address().port}/`);await p.waitForFunction('window.ready',null,{timeout:20000});
const out=path.join(here,'../../assets/pieces');fs.mkdirSync(out,{recursive:true});let n=0;
const ids=await p.evaluate(()=>window.ids);
for(const f of fins)for(const v of Object.keys(ids))for(const id of ids[v]){const d=await p.evaluate(([i,v,f])=>window.shoot(i,v,f),[id,v,f]);fs.writeFileSync(path.join(out,`${id}_${v}_${f}.webp`),Buffer.from(d.split(',')[1],'base64'));n++}
const save=(d,...f)=>fs.writeFileSync(path.join(...f),Buffer.from(d.split(',')[1],'base64'));
for(const f of fins)for(const id of ids.solo){save(await p.evaluate(([i,f])=>window.spin(i,f),[id,f]),out,`${id}_spin_${f}.webp`);n++}
const boxes=path.join(here,'../../assets/box');fs.mkdirSync(boxes,{recursive:true});
for(const b of ['base','cushion','lid','ribbon']){save(await p.evaluate(b=>window.box(b),b),boxes,`${b}.webp`);n++}
await b.close();srv.close();console.log('rendered',n);
