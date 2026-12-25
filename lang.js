// Privacy хуудасны хэл. Тоглоом дээр сонгосон хэлийг ('lang') хуваалцана
function setLang(l){
 document.documentElement.lang=l;document.title=l==='mn'?'Нууцлалын бодлого – Үг хайх':'Privacy Policy – Word Search';
 for(const x of ['mn','en'])document.getElementById('lang-'+x).setAttribute('aria-pressed',x===l);
}
for(const l of ['mn','en'])document.getElementById('lang-'+l).onclick=()=>{setLang(l);try{localStorage.setItem('lang',l)}catch{}};
let l='en';try{if(localStorage.getItem('lang')==='mn')l='mn'}catch{}
setLang(l);
