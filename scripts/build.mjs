// npm run build: нийтэд гаргах файлуудыг жижигрүүлж dist/ хавтаст хийнэ. db/, README, тайлбар орохгүй
import {rm,mkdir,cp,readFile,writeFile} from 'node:fs/promises';import {transform} from 'esbuild';
await rm('dist',{recursive:true,force:true});await mkdir('dist');
for(const f of ['fonts','img','vendor','_headers'])await cp(f,'dist/'+f,{recursive:true});
for(const f of ['app.js','lang.js','config.js','style.css'])await writeFile('dist/'+f,(await transform(await readFile(f,'utf8'),{loader:f.endsWith('css')?'css':'js',minify:true,charset:'utf8'})).code);
for(const f of ['index.html','privacy.html'])await writeFile('dist/'+f,(await readFile(f,'utf8')).replace(/<!--[\s\S]*?-->\n?/g,''));
console.log('dist/ бэлэн боллоо');
