const $=id=>document.getElementById(id);
let N=8,level=1,total=3,won=false,id,found=0,start=null,timer,t0,cells=[];
const db=supabase.createClient(SUPABASE_URL,SUPABASE_KEY);
async function rpc(fn,args){const{data,error}=await db.rpc(fn,args);if(error)throw Error(error.message);return data}
function api(path,d){
 if(path==='new')return rpc('new_game',{lv:d.lv,lang});
 if(path==='guess')return rpc('guess',{game:d.id,a:d.a,b:d.b});
 return rpc('top10').then(top=>({top}));
}
const fail=e=>$('msg').textContent=e.message;
const fmt=s=>(s/60|0)+':'+String(s%60).padStart(2,'0');
const item=(text,key)=>{const li=document.createElement('li');li.textContent=text;if(key)li.id='w-'+key;return li};
const MN={'Word Search':'Үг хайх','Level':'Үе','Time':'Хугацаа','Found':'Олсон','Leaderboard':'Шилдэг тоглогчид','New game':'Шинэ тоглоом','Restart level':'Үеийг дахин эхлэх','Next level':'Дараагийн үе','Log in':'Нэвтрэх','Log out':'Гарах','Create account':'Бүртгүүлэх','I have an account':'Бүртгэлтэй юу? Нэвтрэх','Forgot password?':'Нууц үг мартсан?','Continue with Google':'Google-ээр нэвтрэх','or use email':'эсвэл имэйлээр','Username':'Хэрэглэгчийн нэр','Email':'Имэйл','Password':'Нууц үг','New password':'Шинэ нууц үг','Save password':'Нууц үг хадгалах','Playing as guest':'Зочноор тоглож байна','Level complete!':'Үе дууслаа!','Log in to play past level 10.':'10-р үеэс цааш тоглохын тулд нэвтэрнэ үү.'};
let lang='en';try{lang=localStorage.getItem('lang')==='mn'?'mn':'en'}catch{}
const T=s=>lang==='mn'&&MN[s]||s;
function translate(){
 for(const el of document.querySelectorAll('h1,h2,small,button:not([data-i]):not(#x):not(#lang),label,.or,#who')){
  const n=[...el.childNodes].find(c=>c.nodeType===3&&c.textContent.trim());if(!n)continue;
  const s=n.textContent.trim(),en=Object.keys(MN).find(k=>MN[k]===s)||s;n.textContent=T(en);
 }
 $('lang').textContent=lang==='mn'?'English':'Монгол';document.documentElement.lang=lang;
}
let saved=1;try{saved=+localStorage.getItem('level')||1}catch{}
async function newGame(){
 if(!signedIn&&saved>10){$('msg').textContent=T('Log in to play past level 10.');open_('register');return}
 const g=await api('new',{lv:saved});id=g.id;found=0;start=null;won=false;N=g.size;level=g.level;total=g.words.length;
 $('level').textContent=level;$('new').textContent=T('Restart level');
 $('grid').style.gridTemplateColumns=`repeat(${N},1fr)`;$('grid').style.maxWidth=Math.min(560,N*40)+'px';
 $('grid').replaceChildren(...[...g.grid].map((l,i)=>{const b=document.createElement('button');b.type='button';b.textContent=l;b.dataset.i=i;return b}));
 cells=[...$('grid').children];$('words').replaceChildren(...g.words.map(w=>item(w,w)));
 $('count').textContent='0/'+total;$('msg').textContent='';$('time').textContent='0:00';
 clearInterval(timer);t0=Date.now();timer=setInterval(()=>$('time').textContent=fmt((Date.now()-t0)/1000|0),250);
}
function line(a,b){
 const r=a/N|0,c=a%N,dr=(b/N|0)-r,dc=b%N-c,n=Math.max(Math.abs(dr),Math.abs(dc));
 if(dr&&dc&&Math.abs(dr)!==Math.abs(dc))return [];
 return Array.from({length:n+1},(_,i)=>(r+Math.sign(dr)*i)*N+c+Math.sign(dc)*i);
}
function paint(path){cells.forEach((el,i)=>el.classList.toggle('sel',path.includes(i)))}
async function finish(end){
 const a=start,path=line(a,end),game=id;start=null;paint([]);
 if(path.length<2)return;
 try{
  const r=await api('guess',{id:game,a,b:end});
  if(!r.word||game!==id)return;
  path.forEach(i=>cells[i].classList.add('found'));$('w-'+r.word).className='done';
  found=Math.max(found,r.found);$('count').textContent=found+'/'+total;
  if(r.time!==undefined){
   clearInterval(timer);$('time').textContent=fmt(r.time);won=true;saved=level+1;
   try{localStorage.setItem('level',saved)}catch{}
   $('msg').textContent=T('Level')+' '+level+' · '+T('Level complete!');$('new').textContent=T('Next level');await board()
  }
 }catch(e){fail(e)}
}
const at=e=>{const el=document.elementFromPoint(e.clientX,e.clientY);return el&&el.parentNode===$('grid')?+el.dataset.i:null};
function tap(i){if(start===null){start=i;paint([i])}else finish(i)}
let down=null;
$('grid').onpointerdown=e=>{const i=at(e);if(i===null)return;down=i;if(start===null){start=i;paint([i])}};
document.onpointermove=e=>{const i=at(e);if(start!==null&&i!==null)paint(line(start,i))};
document.onpointerup=e=>{if(down===null)return;const i=at(e);if(i===null){start=null;paint([])}else if(i!==start)finish(i);else if(down!==i){start=null;paint([])}down=null};
document.onpointercancel=()=>{down=start=null;paint([])};
$('grid').onclick=e=>{if(e.detail===0&&e.target.dataset.i)tap(+e.target.dataset.i)};
async function board(){
 const {top}=await api('top');
 $('top').replaceChildren(...top.map(r=>item(r.name+' · '+T('Level')+' '+r.level)));
}
let mode='login',signedIn=false;
const ok=({data,error})=>{if(error)throw Error(error.message);return data};
const say=t=>$('amsg').textContent=t;
function setMode(m){
 mode=m;say('');
 const title={login:'Log in',register:'Create account',save:'New password'}[m];
 $('atitle').textContent=title;$('go').textContent=m==='save'?'Save password':title;
 $('fname').hidden=m!=='register';$('femail').hidden=m==='save';
 for(const s of ['#google','.or','.links'])$('account').querySelector(s).hidden=m==='save';
 $('forgot').hidden=m!=='login';$('swap').textContent=m==='login'?'Create account':'I have an account';translate();
 $('pass').autocomplete=m==='login'?'current-password':'new-password';
}
function open_(m){setMode(m);if(!$('auth').open)$('auth').showModal()}
function show(user){
 setTimeout(translate);
 signedIn=!!user;$('open').hidden=signedIn;$('out').hidden=!signedIn;$('me').hidden=!signedIn;
 $('who').textContent=!user?'Playing as guest':'Playing as '+(user.app_metadata.provider==='email'?user.user_metadata.name:'player_'+user.id.replace(/-/g,'').slice(0,8));
}
$('open').onclick=()=>open_('login');
$('x').onclick=()=>$('auth').close();
$('swap').onclick=()=>setMode(mode==='login'?'register':'login');
$('google').onclick=async()=>{try{ok(await db.auth.signInWithOAuth({provider:'google',options:{redirectTo:location.origin}}))}catch(x){say(x.message)}};
$('forgot').onclick=async()=>{
 const email=$('email').value.trim();if(!email){say('Enter your email first.');return}
 try{ok(await db.auth.resetPasswordForEmail(email,{redirectTo:location.origin}));say('If that email has an account, a reset link is on its way.')}catch(x){say(x.message)}
};
$('out').onclick=async()=>{try{ok(await db.auth.signOut());signedIn=false;saved=1;try{localStorage.removeItem('level')}catch{}await newGame()}catch(x){fail(x)}};
$('account').onsubmit=async e=>{
 e.preventDefault();
 const email=$('email').value.trim(),password=$('pass').value,name=$('name').value.trim();
 try{
  if(mode==='register'&&!/^\w{3,16}$/.test(name))throw Error('Username: 3–16 letters, numbers or _.');
  if(password.length<8)throw Error('Password needs at least 8 characters.');
  if(mode==='save'){ok(await db.auth.updateUser({password}))}
  else if(mode==='register'){
   const r=ok(await db.auth.signUp({email,password,options:{data:{name},emailRedirectTo:location.origin}}));
   if(!r.session){say('Check your email to confirm your account.');return}
  }else ok(await db.auth.signInWithPassword({email,password}));
  $('pass').value='';$('auth').close();
  if(mode!=='save'){signedIn=true;await newGame()}
 }catch(x){say(x.message)}
};
$('lang').onclick=()=>{lang=lang==='mn'?'en':'mn';try{localStorage.setItem('lang',lang)}catch{}translate();newGame().then(board).catch(fail)};
translate();
$('new').onclick=()=>newGame().catch(fail);
db.auth.onAuthStateChange((event,session)=>{show(session?.user);if(event==='PASSWORD_RECOVERY')open_('save')});
db.auth.getSession().then(({data})=>{signedIn=!!data?.session;return newGame()}).then(board).catch(fail);

async function askName(user){
 if(!user||user.app_metadata.provider==='email')return;
 try{
  const name=await rpc('my_name');if(!name)return;
  if(!name.startsWith('player_')){$('who').textContent=name;return}
  const g=(user.user_metadata.name||'').replace(/[^A-Za-z0-9_А-Яа-яЁёӨөҮү ]/g,'').slice(0,16).trim();
  $('nname').value=g.length>=3?g:name;if(!$('nick').open)$('nick').showModal();
 }catch(e){fail(e)}
}
$('nform').onsubmit=async e=>{
 e.preventDefault();
 try{$('who').textContent=await rpc('set_name',{n:$('nname').value});$('nick').close();await board()}catch(x){$('nmsg').textContent=x.message}
};
db.auth.onAuthStateChange((event,session)=>{setTimeout(()=>askName(session?.user),100)});

$('me').onclick=async()=>{
 try{
  const p=await rpc('my_profile'),{data}=await db.auth.getUser(),mn=lang==='mn';
  $('pname').value=p.name;$('pmsg').textContent='';
  $('pinfo').textContent=(mn?'Имэйл: ':'Email: ')+data.user.email+'\n'+(mn?'Одоогийн үе: ':'Current level: ')+p.level+'\n'+(mn?'Байр: ':'Rank: ')+(p.rank??'–');
  $('ptitle').textContent=mn?'Миний мэдээлэл':'Profile';$('pclose').textContent=mn?'Хаах':'Close';
  $('pform').querySelector('button').textContent=mn?'Нэр хадгалах':'Save name';
  $('prof').showModal();
 }catch(e){fail(e)}
};
$('pclose').onclick=()=>$('prof').close();
$('pform').onsubmit=async e=>{
 e.preventDefault();
 try{$('who').textContent=await rpc('set_name',{n:$('pname').value});$('pmsg').textContent=lang==='mn'?'Хадгаллаа.':'Saved.';await board()}catch(x){$('pmsg').textContent=x.message}
};
