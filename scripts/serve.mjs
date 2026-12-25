// npm start: сайтыг өөрийн компьютер дээр ажиллуулна (http://localhost:3000)
import http from 'node:http';import {readFile} from 'node:fs/promises';import path from 'node:path';
const root=path.resolve(process.argv[2]||'.'),port=process.env.PORT||3000;
const type={'.html':'text/html; charset=utf-8','.js':'text/javascript; charset=utf-8','.css':'text/css; charset=utf-8','.woff2':'font/woff2','.webp':'image/webp'};
const head=Object.fromEntries((await readFile(path.join(root,'_headers'),'utf8')).split('\n').filter(l=>/^\s+\S+:/.test(l)&&!/Strict-Transport/.test(l)).map(l=>{const i=l.indexOf(':');return [l.slice(0,i).trim(),l.slice(i+1).trim()]}));
http.createServer(async(q,r)=>{
 try{
  let p=decodeURIComponent(new URL(q.url,'http://x').pathname);if(p==='/')p='/index.html';
  const f=path.join(root,p);if(!f.startsWith(root+path.sep)||!type[path.extname(f)])throw 0;
  const body=await readFile(f);r.writeHead(200,{...head,'Content-Type':type[path.extname(f)],'Cache-Control':'no-store'});r.end(body);
 }catch{r.writeHead(404);r.end('404')}
}).listen(port,'127.0.0.1',()=>console.log(`http://localhost:${port}`));
