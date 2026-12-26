// ===== 1. ЕРӨНХИЙ =====
// $('id') = HTML доторх элементийг id-аар нь олох товчлол
const $=id=>document.getElementById(id);
let N=8,level=1,total=3,won=false,id,found=0,start=null,timer,t0,cells=[];
// Google-ээс алдаатай буцаж ирсэн бол шалтгаан нь хаягийн мөрөнд байдаг
const loginError=new URLSearchParams(location.hash.slice(1)).get('error_description')||new URLSearchParams(location.search).get('error_description');
// Supabase холболт. Хаяг, түлхүүр нь config.js дотор байна
const db=supabase.createClient(SUPABASE_URL,SUPABASE_KEY);
// Өгөгдлийн сангийн функц дуудах (db/ хавтас доторх SQL функцүүд)
async function rpc(fn,args){const{data,error}=await db.rpc(fn,args);if(error)throw Error(error.message);return data}
function api(path,d){
 if(path==='new')return rpc('new_game',{lv:d.lv,lang,...(pass&&{pass})});
 if(path==='guess')return rpc('guess',{game:d.id,a:d.a,b:d.b});
 return rpc('top10').then(top=>({top}));
}
const fail=e=>$('msg').textContent=T(e.message);
const fmt=s=>(s/60|0)+':'+String(s%60).padStart(2,'0');
const item=text=>{const li=document.createElement('li');li.textContent=text;return li};

// ===== 2. ХЭЛ (англи / монгол) =====
// Шинэ орчуулга нэмэхдээ 'English':'Монгол' хэлбэрээр энд бичнэ. Монгол утга нь давхцах ёсгүй
const MN={'Tap a found word to hear it.':'Олсон үгээ дарвал дуудлага нь сонсогдоно.','Word Search':'Үг хайх','Level':'Үе','Time':'Хугацаа','Found':'Олсон','Leaderboard':'Шилдэг тоглогчид','New game':'Шинэ тоглоом','Restart level':'Үеийг дахин эхлэх','Next level':'Дараагийн үе','Log in':'Нэвтрэх','Log out':'Гарах','Create account':'Бүртгүүлэх','I have an account':'Бүртгэлтэй бол нэвтрэх','Forgot password?':'Нууц үгээ мартсан','Continue with Google':'Google-ээр нэвтрэх','or use email':'эсвэл имэйлээр','Username':'Хэрэглэгчийн нэр','Email':'Имэйл','Password':'Нууц үг','New password':'Шинэ нууц үг','Save password':'Нууц үг хадгалах','Rank':'Байр','Current password':'Одоогийн нууц үг','Current password is wrong.':'Одоогийн нууц үг буруу байна.','Show':'Харах','Hide':'Нуух','Use both letters and numbers.':'Үсэг, тоо хоёулаа орсон байх ёстой.','This password is too easy to guess.':'Амархан таагдах нууц үг байна. Өөрийг сонгоорой.','Too many requests. Wait a minute.':'Хэт олон удаа оролдлоо. Нэг минут хүлээгээрэй.','Too fast. Try again.':'Хэтэрхий хурдан байна. Дахиад үзээрэй.','Now':'Одоо','Log in to play past level 10.':'10-р үеэс цааш нэвтэрч тоглоно.',
 'Profile':'Миний мэдээлэл','Player name':'Тоглогчийн нэр','Save':'Хадгалах',
 'Levels passed':'Давсан үе','Add photo':'Зураг нэмэх','Change photo':'Зураг солих','Remove photo':'Зураг устгах','Could not use this photo.':'Энэ зураг болохгүй байна. JPG эсвэл PNG зураг сонгоорой.','Set password':'Нууц үг үүсгэх','Change password':'Нууц үг солих','Repeat new password':'Шинэ нууц үгээ давтах','Code from email':'Имэйлээр ирсэн код',
 'Saved.':'Хадгаллаа.','Password saved.':'Нууц үг хадгалагдлаа.','Passwords do not match.':'Хоёр нууц үг таарахгүй байна.',
 'Password needs at least 8 characters.':'Нууц үг 8-аас доошгүй тэмдэгттэй байна.','Username: 3–16 letters, numbers or _.':'Нэр 3-16 тэмдэгт байна. Латин үсэг, тоо, _ болно.',
 'We emailed you a code. Enter it and save again.':'Имэйл рүү код явууллаа. Кодоо оруулаад дахиад хадгалаарай.',
 'Signed in with Google. Set a password to also log in with your email.':'Google-ээр нэвтэрсэн байна. Нууц үг үүсгэчихвэл имэйлээрээ бас нэвтэрнэ.',
 'That name is taken.':'Ийм нэртэй тоглогч байна. Өөр нэр сонгоорой.','Use 3-16 letters, numbers, spaces or _.':'Нэр 3-16 тэмдэгт байна. Үсэг, тоо, зай, _ болно.',
 'Game expired. Start a new game.':'Тоглоомын хугацаа дууссан. Шинээр эхлээрэй.','Enter your email first.':'Эхлээд имэйлээ бичээрэй.',
 'If that email has an account, a reset link is on its way.':'Энэ имэйл бүртгэлтэй бол нууц үг сэргээх линк очно.','Check your email to confirm your account.':'Имэйл рүү линк явууллаа. Дарж бүртгэлээ баталгаажуулаарай.',
 'Invalid login credentials':'Имэйл эсвэл нууц үг буруу байна.','Email not confirmed':'Имэйлээ баталгаажуулаагүй байна.','User already registered':'Энэ имэйлээр бүртгүүлчихсэн байна.',
 'New password should be different from the old password.':'Шинэ нууц үг хуучнаасаа өөр байх ёстой.'};
let lang='en';try{lang=localStorage.getItem('lang')==='mn'?'mn':'en'}catch{}
const T=s=>lang==='mn'&&MN[s]||s;
function translate(){
 for(const el of document.querySelectorAll('h1,h2,small,button:not([data-i]):not(.x),label,.or')){
  const n=[...el.childNodes].find(c=>c.nodeType===3&&c.textContent.trim());if(!n)continue;
  const s=n.textContent.trim(),en=Object.keys(MN).find(k=>MN[k]===s)||s;n.textContent=T(en);
 }
 for(const l of ['mn','en'])$('lang-'+l).setAttribute('aria-pressed',lang===l);
 document.documentElement.lang=lang;renderWho();
}

// ===== 3. ТОГЛООМ =====
// saved = тоглох үе. Зочных browser-т, нэвтэрсэн хүнийх Supabase-д хадгалагдана
// pass = зочны үеийг баталсан серверийн тасалбар. Бүртгүүлэхэд ахиц нь шилжинэ
let saved=1,pass=null;try{pass=localStorage.getItem('pass');if(pass)saved=+localStorage.getItem('level')||1}catch{}
function keep(k,v){try{v===null?localStorage.removeItem(k):localStorage.setItem(k,v)}catch{}}
// Олсон үгсийн өнгө
const INK=['#ffd45c','#7fe0c3','#ff9ac4','#9cc3ff','#ffb27a','#c9a8ff','#b8e986','#ff8f8f','#8fe3f0','#f3b8ef'];
function stroke(a,b,color){
 const l=document.createElementNS('http://www.w3.org/2000/svg','line');
 for(const [k,v] of [['x1',a%N+.5],['y1',(a/N|0)+.5],['x2',b%N+.5],['y2',(b/N|0)+.5],['stroke',color]])l.setAttribute(k,v);
 $('ink').append(l);return l;
}
let run=0;
async function newGame(){
 // Зочин 10-р үе хүртэл тоглоно, цааш нь бүртгүүлэх шаардлагатай
 if(!signedIn&&saved>10){$('msg').textContent=T('Log in to play past level 10.');open_('register');return}
 // Хурдан олон дарахад зөвхөн хамгийн сүүлийн хүсэлтийг хэрэглэнэ
 const my=++run,g=await api('new',{lv:saved});if(my!==run)return;id=g.id;found=0;start=null;won=false;N=g.size;level=saved=g.level;if(signedIn&&pass){pass=null;keep('pass',null)}total=g.words.length;
 $('level').textContent=level;$('new').textContent=T('Restart level');$('new').className='quiet';
 $('grid').style.gridTemplateColumns=`repeat(${N},1fr)`;$('grid').style.setProperty('--n',N);
 $('ink').setAttribute('viewBox',`0 0 ${N} ${N}`);$('ink').replaceChildren();
 $('grid').replaceChildren(...[...g.grid].map((l,i)=>{const b=document.createElement('button');b.type='button';b.textContent=l;b.dataset.i=i;return b}));
 cells=[...$('grid').children];$('words').replaceChildren(...g.words.map((w,i)=>chip(w,g.clues?.[i])));$('hear').hidden=true;
 $('count').textContent='0/'+total;$('msg').textContent='';$('time').textContent='0:00';
 clearInterval(timer);t0=Date.now();timer=setInterval(()=>$('time').textContent=fmt((Date.now()-t0)/1000|0),250);
}
// a-аас b хүртэлх шулуун (хөндлөн, босоо, ташуу) нүднүүд
function line(a,b){
 const r=a/N|0,c=a%N,dr=(b/N|0)-r,dc=b%N-c,n=Math.max(Math.abs(dr),Math.abs(dc));
 if(dr&&dc&&Math.abs(dr)!==Math.abs(dc))return [];
 return Array.from({length:n+1},(_,i)=>(r+Math.sign(dr)*i)*N+c+Math.sign(dc)*i);
}
// Сонгож байгаа үсгүүдийг ягаан зураасаар харуулна
let pen=null;
function paint(path){
 cells.forEach((el,i)=>el.classList.toggle('sel',path.includes(i)));
 if(pen)pen.remove();pen=path.length?stroke(path[0],path[path.length-1],'#ff5fa8'):null;
}
// Үгийн жагсаалтын нэг мөр. Далд үг серверээс "J______" хэлбэрээр ирнэ, clue = монгол утга (англи үгэнд)
function chip(w,clue){
 const li=item(w.includes('_')?w[0]+' _'.repeat(w.length-1):w);li.dataset.w=w;
 if(clue){li.dataset.clue=clue;li.append(gloss(clue))}
 return li;
}
function gloss(t,l='mn'){const s=document.createElement('span');s.lang=l;s.textContent=t;return s}
// Олсон үг жагсаалтын аль мөр болохыг олно
function rowOf(w,mn){
 const rows=[...$('words').children].filter(li=>!li.classList.contains('done')),mask=w[0]+'_'.repeat(w.length-1);
 return rows.find(li=>li.dataset.w===w)||rows.find(li=>li.dataset.w===mask&&(!li.dataset.clue||li.dataset.clue===mn));
}
// Олсон үгийг дарахад англи дуудлагыг нь browser өөрөө уншина (монгол үгэнд англи орчуулгыг нь)
const canSpeak='speechSynthesis' in window;
function speak(w){speechSynthesis.cancel();const u=new SpeechSynthesisUtterance(w.toLowerCase());u.lang='en-US';u.rate=.85;speechSynthesis.speak(u)}
// mn = англи үгийн монгол утга, en = монгол үгийн англи утга. COW-үнээ, НОМ-book хэлбэрээр харуулна
function reveal(li,w,mn,en,color){
 const mean=mn||en;
 li.className='done';li.style.setProperty('--c',color);
 const b=document.createElement(mean&&canSpeak?'button':'b');b.textContent=w;
 if(mean&&canSpeak){b.type='button';b.onclick=()=>speak(mn?w:en);$('hear').hidden=false}
 li.replaceChildren(b,...(mean?[gloss('-'+mean,mn?'mn':'en')]:[]));
}
// Сонгосон үгийг серверт шалгуулна. Бүх үг олдвол r.time ирж, үе дуусна
async function finish(end){
 const a=start,path=line(a,end),game=id;start=null;paint([]);
 if(path.length<2)return;
 try{
  const r=await api('guess',{id:game,a,b:end});
  if(!r.word||game!==id)return;
  const color=INK[(r.found-1)%INK.length],li=rowOf(r.word,r.mn);
  stroke(a,end,color);path.forEach(i=>cells[i].classList.add('found'));if(li)reveal(li,r.word,r.mn,r.en,color);
  found=Math.max(found,r.found);$('count').textContent=found+'/'+total;
  if(r.time!==undefined){
   clearInterval(timer);$('time').textContent=fmt(r.time);won=true;saved=level+1;
   keep('level',saved);if(r.pass){pass=r.pass;keep('pass',pass)}
   $('msg').textContent=lang==='mn'?level+'-р үе дууслаа!':'Level '+level+' done!';$('new').textContent=T('Next level');$('new').className='main';await board()
  }
 }catch(e){fail(e)}
}
// Хулгана, хуруугаар чирэх болон товшиж сонгох
const at=e=>{const el=document.elementFromPoint(e.clientX,e.clientY);return el&&el.parentNode===$('grid')?+el.dataset.i:null};
function tap(i){if(start===null){start=i;paint([i])}else finish(i)}
let down=null;
$('grid').onpointerdown=e=>{const i=at(e);if(i===null)return;down=i;if(start===null){start=i;paint([i])}};
document.onpointermove=e=>{const i=at(e);if(start!==null&&i!==null)paint(line(start,i))};
document.onpointerup=e=>{if(down===null)return;const i=at(e);if(i===null){start=null;paint([])}else if(i!==start)finish(i);else if(down!==i){start=null;paint([])}down=null};
document.onpointercancel=()=>{down=start=null;paint([])};
$('grid').onclick=e=>{if(e.detail===0&&e.target.dataset.i)tap(+e.target.dataset.i)};
// Шилдэг 10 тоглогч
async function board(){
 const {top}=await api('top');
 $('top').replaceChildren(...top.map(r=>{
  const li=item(r.name),s=document.createElement('span');s.textContent=T('Levels passed')+': '+r.level;li.append(s);
  if(me&&r.name===myName)li.className='mine';return li;
 }));
}

// ===== 4. НЭВТРЭХ, БҮРТГҮҮЛЭХ =====
// mode: login = нэвтрэх, register = бүртгүүлэх, save = мартсан нууц үгээ шинэчлэх
let mode='login',signedIn=false,me=null,myName='';
const ok=({data,error})=>{if(error)throw Error(error.message);return data};
const say=t=>$('amsg').textContent=T(t);
function setMode(m){
 mode=m;say('');
 const title={login:'Log in',register:'Create account',save:'New password'}[m];
 $('atitle').textContent=title;$('go').textContent=m==='save'?'Save password':title;
 $('fname').hidden=m!=='register';$('m-pass').hidden=m==='login';$('femail').hidden=m==='save';
 for(const s of ['#google','.or','.links'])$('account').querySelector(s).hidden=m==='save';
 $('forgot').hidden=m!=='login';$('swap').textContent=m==='login'?'Create account':'I have an account';translate();
 $('pass').autocomplete=m==='login'?'current-password':'new-password';
}
// Цонх нээх бүрт нууц үг далдлагдсан байна
function hidePass(){for(const id of ['pass','pw0','pw1','pw2'])eye(id,false)}
function open_(m){setMode(m);hidePass();if(!$('auth').open)$('auth').showModal()}
// Зурагтай бол зураг, зураггүй бол нэрийн эхний үсэг
let photo=null;
function avatar(el){
 if(photo){const i=new Image();i.src=photo;i.alt='';el.replaceChildren(i)}
 else el.textContent=([...myName][0]||'?').toUpperCase();
}
// Нэвтэрсэн хүний зураг, нэрийг дээд талд харуулна. Дарахад Profile нээгдэнэ
function renderWho(){
 $('myname').textContent=myName;
 avatar($('badge'));avatar($('bigpic'));
}
function show(user){
 if(user?.id!==me?.id)photo=null,myName=user?(user.user_metadata.name||user.email||'').split('@')[0].slice(0,16):'';
 me=user||null;signedIn=!!user;
 $('open').hidden=signedIn;$('me').hidden=!signedIn;
 if(signedIn&&mode!=='save'&&$('auth').open)$('auth').close();
 renderWho();
}
$('open').onclick=()=>open_('login');
$('x').onclick=()=>$('auth').close();
$('swap').onclick=()=>setMode(mode==='login'?'register':'login');
// redirectTo хаяг Supabase > Authentication > URL Configuration > Redirect URLs дотор заавал байх ёстой
$('google').onclick=async()=>{try{ok(await db.auth.signInWithOAuth({provider:'google',options:{redirectTo:location.origin}}))}catch(x){say(x.message)}};
$('forgot').onclick=async()=>{
 const email=$('email').value.trim();if(!email){say('Enter your email first.');return}
 try{ok(await db.auth.resetPasswordForEmail(email,{redirectTo:location.origin}));say('If that email has an account, a reset link is on its way.')}catch(x){say(x.message)}
};
$('out').onclick=async()=>{try{ok(await db.auth.signOut());$('prof').close();signedIn=false;saved=1;pass=null;keep('level',null);keep('pass',null);await newGame();await board()}catch(x){fail(x)}};

// Нууц үгийн шаардлага. Алдаагүй бол '' буцаана
function weak(p){
 if(p.length<8)return 'Password needs at least 8 characters.';
 if(!/\p{L}/u.test(p)||!/\d/.test(p))return 'Use both letters and numbers.';
 if(new Set(p.toLowerCase()).size<5||/^(password|qwerty|abc123|12345678|admin|mongol)/i.test(p))return 'This password is too easy to guess.';
 return '';
}
const score=p=>!p?0:weak(p)?1:Math.min(4,2+(p.length>=12)+(/[^\p{L}\d]/u.test(p)||/\p{Lu}/u.test(p)&&/\p{Ll}/u.test(p)));
// Нүдний icon: далд үед зураастай (хаалттай), харагдаж байгаа үед нээлттэй нүд
function eye(id,open){
 const f=$(id),b=f.nextSibling,NS='http://www.w3.org/2000/svg',svg=document.createElementNS(NS,'svg');
 svg.setAttribute('viewBox','0 0 24 24');svg.setAttribute('aria-hidden','true');
 for(const d of ['M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z','M12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6z',...(open?[]:['M4 4l16 16'])]){
  const p=document.createElementNS(NS,'path');p.setAttribute('d',d);svg.append(p);
 }
 f.type=open?'text':'password';b.replaceChildren(svg);b.title=T(open?'Hide':'Show');b.setAttribute('aria-label',b.title);
}
// Нууц үгийн талбар бүрт нүдний товч, шинэ нууц үгэнд хүчийг нь харуулах зураас нэмнэ
for(const id of ['pass','pw0','pw1','pw2']){
 const f=$(id),w=document.createElement('span'),b=document.createElement('button');
 w.className='eye';b.type='button';f.replaceWith(w);w.append(f,b);eye(id,false);
 b.onclick=()=>eye(id,f.type==='password');
 if(id==='pass'||id==='pw1'){
  const m=document.createElement('span'),i=document.createElement('i');m.className='meter';m.style.display='block';m.id='m-'+id;m.append(i);w.after(m);
  f.oninput=()=>i.dataset.s=score(f.value);
 }
}
$('account').onsubmit=async e=>{
 e.preventDefault();
 const email=$('email').value.trim(),password=$('pass').value,name=$('name').value.trim();
 try{
  if(mode==='register'&&!/^\w{3,16}$/.test(name))throw Error('Username: 3–16 letters, numbers or _.');
  if(mode!=='login'&&weak(password))throw Error(weak(password));
  if(mode==='save'){ok(await db.auth.updateUser({password}))}
  else if(mode==='register'){
   const r=ok(await db.auth.signUp({email,password,options:{data:{name},emailRedirectTo:location.origin}}));
   if(!r.session){say('Check your email to confirm your account.');return}
  }else ok(await db.auth.signInWithPassword({email,password}));
  const was=mode;$('pass').value='';$('auth').close();mode='login';
  if(was!=='save'){signedIn=true;await newGame();await board()}
 }catch(x){say(x.message)}
};
// Туг дарахад хэл солигдож, тухайн хэлний үгтэй тоглоом шинээр эхэлнэ
for(const l of ['mn','en'])$('lang-'+l).onclick=()=>{if(lang===l)return;lang=l;keep('lang',l);translate();newGame().then(board).catch(fail)};
translate();

// ===== 5. ХУУДАС НЭЭГДЭХЭД =====
$('new').onclick=()=>newGame().catch(fail);
// Нэвтрэх, гарах бүрт энэ ажиллана. Энэ дотор Supabase-ийг шууд дуудвал гацдаг тул setTimeout ашиглав
db.auth.onAuthStateChange((event,session)=>{
 show(session?.user);
 if(event==='PASSWORD_RECOVERY')open_('save');
 setTimeout(()=>loadName(session?.user));
});
db.auth.getSession().then(({data})=>{signedIn=!!data?.session;return newGame()}).then(board).catch(fail).then(()=>{
 // Google нэвтрэлт амжилтгүй болж буцаж ирвэл шалтгааныг нь харуулна
 if(loginError&&!signedIn){open_('login');say(loginError);history.replaceState(null,'',location.pathname)}
});

// ===== 6. ТОГЛОГЧИЙН НЭР =====
// Нэрийг profiles хүснэгтээс авна. Түр нэртэй (player_...) хүнээс жинхэнэ нэрийг нь нэг удаа асууна
let asked=null;
async function loadName(user){
 if(!user)return;
 try{
  const name=await rpc('my_name');if(!name||me?.id!==user.id)return;
  myName=name;renderWho();
  // 7-р SQL ажиллаагүй бол зураггүйгээр үргэлжилнэ
  const p=await rpc('my_avatar').catch(()=>null);if(me?.id!==user.id)return;photo=p;renderWho();
  let done=false;try{done=localStorage.getItem('named')===user.id}catch{}
  if(!name.startsWith('player_')||done||asked===user.id||$('auth').open)return;
  asked=user.id;
  const g=(user.user_metadata.name||'').replace(/[^A-Za-z0-9_А-Яа-яЁёӨөҮү ]/g,'').slice(0,16).trim();
  $('nname').value=g.length>=3?g:name;$('nmsg').textContent='';if(!$('nick').open)$('nick').showModal();
 }catch(e){fail(e)}
}
async function saveName(value){
 myName=await rpc('set_name',{n:value});renderWho();
 try{localStorage.setItem('named',me.id)}catch{}
 await board();
}
$('nform').onsubmit=async e=>{
 e.preventDefault();
 try{await saveName($('nname').value);$('nick').close()}catch(x){$('nmsg').textContent=T(x.message)}
};

// ===== 7. PROFILE ЦОНХ =====
// Google-ээр бүртгүүлсэн хүнд нууц үг байхгүй тул "солих" биш "үүсгэх" гэж харуулна
const hasPass=()=>me.app_metadata.provider==='email'||!!me.user_metadata.has_password;
function passTitle(){$('fold').hidden=!hasPass();$('pwtitle').textContent=$('pwopen').textContent=T(hasPass()?'Change password':'Set password');$('pwhint').hidden=hasPass()}
// Давсан үе = шилдэг хугацаа, одоогийн үе = Одоо. Энэ хувилбараас өмнө давсан үед хугацаа байхгүй тул ✓
function levels(p){
 const now=p.level,times=p.times||{};
 $('pcount').textContent=now-1;
 $('plevels').replaceChildren(...Array.from({length:now},(_,i)=>{
  const n=i+1,li=document.createElement('li'),b=document.createElement('b'),t=document.createElement('span');
  b.textContent=n;t.textContent=n===now?T('Now'):times[n]===undefined?'✓':fmt(times[n]);
  li.className=n===now?'now':'';li.append(b,t);return li;
 }));
}
// Товч дарахад хэсгийг нээж, хаана
function toggle(btn,box,on=$(box).hidden){$(box).hidden=!on;$(btn).setAttribute('aria-expanded',on)}
function photoMenu(){$('addpic').textContent=T(photo?'Change photo':'Add photo');$('delpic').hidden=!photo}
$('pic').onclick=()=>{toggle('pic','pmenu');if($('pmenu').hidden)toggle('pwopen','pwform',false)};
$('pwopen').onclick=()=>{toggle('pwopen','pwform');if(!$('pwform').hidden)$(hasPass()?'pw0':'pw1').focus()};
$('lvopen').onclick=()=>{toggle('lvopen','plevels');$('plevels').scrollTop=$('plevels').scrollHeight};
$('addpic').onclick=()=>$('file').click();
async function savePhoto(img){
 $('picmsg').textContent='';
 try{await rpc('set_avatar',{img});photo=img;renderWho();photoMenu();$('picmsg').textContent=T('Saved.')}catch(x){$('picmsg').textContent=T(x.message)}
}
$('delpic').onclick=()=>savePhoto(null);
// Сонгосон зургийн голыг 256x256 болгож тайраад хадгална
$('file').onchange=async()=>{
 const f=$('file').files[0];$('file').value='';if(!f)return;
 let img;
 try{
  const b=await createImageBitmap(f),n=Math.min(b.width,b.height),c=document.createElement('canvas'),x=c.getContext('2d');
  c.width=c.height=256;x.fillStyle='#fff';x.fillRect(0,0,256,256);
  x.drawImage(b,(b.width-n)/2,(b.height-n)/2,n,n,0,0,256,256);img=c.toDataURL('image/jpeg',.85);
 }catch{$('picmsg').textContent=T('Could not use this photo.');return}
 await savePhoto(img);
};
$('me').onclick=async()=>{
 if(!me)return;
 try{
  const p=await rpc('my_profile');
  if(!p)throw Error('Profile not found.');
  $('pname').value=p.name;$('pw0').value=$('pw1').value=$('pw2').value=$('pcode').value='';$('fcode').hidden=true;
  $('pmsg').textContent=$('pwmsg').textContent=$('picmsg').textContent='';
  toggle('pic','pmenu',false);toggle('pwopen','pwform',false);toggle('lvopen','plevels',false);photoMenu();hidePass();
  $('pemail').textContent=me.email;$('plv').textContent=p.level;$('prank').textContent=p.rank??'–';
  passTitle();$('prof').showModal();levels(p);
 }catch(e){fail(e)}
};
$('pclose').onclick=()=>$('prof').close();
$('pform').onsubmit=async e=>{
 e.preventDefault();
 try{await saveName($('pname').value);$('pmsg').textContent=T('Saved.')}catch(x){$('pmsg').textContent=T(x.message)}
};
$('pwform').onsubmit=async e=>{
 e.preventDefault();
 const password=$('pw1').value,out=t=>$('pwmsg').textContent=T(t);
 if(weak(password))return out(weak(password));
 if(password!==$('pw2').value)return out('Passwords do not match.');
 const change={password,data:{has_password:true}},code=$('pcode').value.trim();
 if(code)change.nonce=code;
 try{
  // Нээлттэй орхисон компьютерээс өөр хүн солихоос хамгаалж одоогийн нууц үгийг шалгана
  if(hasPass()&&!code){
   const r=await db.auth.signInWithPassword({email:me.email,password:$('pw0').value||'-'});
   if(r.error)return out(r.error.code==='invalid_credentials'?'Current password is wrong.':r.error.message);
  }
  const {data,error}=await db.auth.updateUser(change);
  // Удаан нэвтэрсэн байсан бол Supabase имэйлээр код шаардаж болно
  if(error?.code==='reauthentication_needed'){ok(await db.auth.reauthenticate());$('fcode').hidden=false;return out('We emailed you a code. Enter it and save again.')}
  if(error)throw error;
  await db.auth.signOut({scope:'others'}); // бусад төхөөрөмж дээрээс гаргана
  me=data.user;$('pw0').value=$('pw1').value=$('pw2').value=$('pcode').value='';$('fcode').hidden=true;passTitle();out('Password saved.');
 }catch(x){out(x.message)}
};

// ===== 8. ПОСТЕР ДЭЭР ОРОХ ЦАС =====
// Зураг дээр тавьсан canvas. Постер дэлгэцэд харагдаж байх үед л хөдөлнө. Цас хэрэггүй болбол энэ хэсэг, #snow хоёрыг устгана
const snow=$('snow');
if(snow){
 const x=snow.getContext('2d'),still=matchMedia('(prefers-reduced-motion:reduce)').matches;
 let w=0,h=0,flakes=[],raf=0,last=0;
 // z = ойр, хол. Ойрын цас том, хурдан
 const flake=()=>{const z=Math.random();return{x:Math.random()*w,y:Math.random()*h,r:1.2+z*z*3,v:18+z*34,a:.55+z*.45,p:Math.random()*6.3,s:.5+Math.random()}};
 function draw(){x.clearRect(0,0,w,h);x.fillStyle='#fff';for(const f of flakes){x.globalAlpha=f.a;x.beginPath();x.arc(f.x+Math.sin(f.p)*8,f.y,f.r,0,6.3);x.fill()}}
 function step(t){
  const d=Math.min(.05,(t-last)/1000);last=t;
  for(const f of flakes){f.y+=f.v*d;f.p+=f.s*d;if(f.y>h+6){f.y=-6;f.x=Math.random()*w}}
  draw();raf=requestAnimationFrame(step);
 }
 new ResizeObserver(()=>{
  const k=Math.min(2,devicePixelRatio||1);w=snow.clientWidth;h=snow.clientHeight;
  snow.width=w*k;snow.height=h*k;x.setTransform(k,0,0,k,0,0);
  flakes=Array.from({length:Math.min(110,w*h/1700|0)},flake);draw();
 }).observe(snow);
 if(!still)new IntersectionObserver(([e])=>{cancelAnimationFrame(raf);if(e.isIntersecting){last=performance.now();raf=requestAnimationFrame(step)}}).observe(snow);
}

// Leaderboard 30 секунд тутам болон tab руу буцаж ороход шинэчлэгдэнэ. Алдвал чимээгүй, дараагийн удаа дахин оролдоно
const refresh=()=>{if(!document.hidden)board().catch(()=>{})};
setInterval(refresh,30000);
document.addEventListener('visibilitychange',refresh);
