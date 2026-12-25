-- 9. МОНГОЛ, АНГЛИ ҮГИЙН САН + ХҮНДРЭЛ. 8-р файлын ДАРАА бүтнээр нь ажиллуулна. Дахин ажиллуулсан ч аюулгүй.
-- Хэрэглэгч, үе, хугацаа устахгүй. Үүний дараа 8-р файлыг дахин ажиллуулбал энэ файлыг ч дахин ажиллуул.

-- А. Үгийн зэрэг: 1 = өдөр тутмын, 2 = дунд, 3 = хийсвэр, урт.
--    Шинэ үг нэмэх бол тохирох мөрөнд нь ТОМ үсгээр, зайгүй, 3-11 үсэгтэй нэмнэ.
alter table public.words add column if not exists tier int not null default 2 check(tier between 1 and 3);
alter table public.words add column if not exists mn text; -- англи үгийн монгол утга
insert into public.words(lang,word,tier) select 'mn', x, 1 from unnest(string_to_array('НОМ БАГШ СУРАГЧ ДЭВТЭР НАЙЗ МОРЬ ТЭМЭЭ ХОНЬ ЯМАА ҮХЭР УУЛ ГОЛ НУУР ТЭНГЭР НАР САР САЛХИ БОРОО ЦАС ЦЭЦЭГ МОД ӨВӨЛ ХАВАР ЗУН НАМАР ЗАМ ХЭЛ ЭЭЖ ААВ ӨВӨӨ ЭМЭЭ БАЯР ХОТ ТАЛ ТОГЛООМ ЭГЧ ДҮҮ ХҮҮ ОХИН ГЭР ХААЛГА ЦОНХ ШИРЭЭ САНДАЛ ДЭР АЯГА ТАВАГ ХАЛБАГА СЭРЭЭ ХУТГА ТОГОО МАХ СҮҮ ЦАЙ ТАЛХ БУДАА ГУРИЛ ДАВС АЛИМ ТӨМС ЛУУВАН СОНГИНО БАЙЦАА ӨНДӨГ НОХОЙ МУУР ЗАГАС ШУВУУ ТАХИА ГАХАЙ ЧОНО ҮНЭГ ТУУЛАЙ БААВГАЙ БАР ЗААН МОГОЙ ГАР ХӨЛ НҮД ЧИХ ХАМАР ШҮД ТОЛГОЙ ЗҮРХ ХУРУУ МАЛГАЙ ГУТАЛ ӨМД ЦАМЦ БЭЭЛИЙ УЛААН ЦЭНХЭР НОГООН ШАР ЦАГААН ХАР МАШИН АВТОБУС ОНГОЦ ДУГУЙ УТАС ЦАГ ЗУРАГ ДУУ БӨМБӨГ ХАНА ГАЛ ЧУЛУУ ЭЛС ҮҮЛ МӨС',' ')) x on conflict(lang,word) do update set tier=excluded.tier;
insert into public.words(lang,word,tier) select 'mn', x, 2 from unnest(string_to_array('БҮРГЭД СУРГУУЛЬ ХИЧЭЭЛ МЭДЛЭГ АЯЛАЛ ИРЭЭДҮЙ АМЖИЛТ ТҮҮХ УХААН АЙРАГ НААДАМ ХӨДӨӨ ХӨГЖИМ ГЭРЭЛ ЦЭЦЭРЛЭГ БУУЗ ХУУШУУР ЦУЙВАН ААРУУЛ БООРЦОГ ӨРӨМ ЭЭЗГИЙ ТАРАГ БЯСЛАГ ХОРХОГ БАНШ ДЭЭЛ ХАНТААЗ ХӨӨМИЙ ТООНО БАГАНА ЭСГИЙ ЭМЭЭЛ ХАЗААР ТАШУУР УУРГА ШАГАЙ АРСЛАН НАЧИН ГАРЬД НҮҮДЭЛ МАЛЧИН ХАДАГ ОВОО ХӨӨРӨГ ГОВЬ ТАЙГА ХӨНДИЙ БУЛАГ АРШААН НУТАГ ИРВЭС АРГАЛЬ ЯНГИР ЗЭЭР ТАХЬ ХУЛАН МАНУУЛ МАЗААЛАЙ ТАРВАГА ЗАРАА ХЭРЭМ ТОГОРУУ ГАЛУУ НУГАС ШОНХОР ХАРЦАГА ЭРВЭЭХЭЙ ЗӨГИЙ ШОРГООЛЖ ЭМНЭЛЭГ ДЭЛГҮҮР МУЗЕЙ ТЕАТР КИНО ЗАХИДАЛ СОНИН СЭТГҮҮЛ ТОЛЬ БИЧИГ ҮСЭГ ЗУРААЧ ЖОЛООЧ ТОГООЧ ЭМЧ БАРИЛГАЧИН ИНЖЕНЕР ЗОХИОЛЧ ДУУЧИН ЖҮЖИГЧИН ТАМИРЧИН НИСГЭГЧ ЦАГДАА ОЮУТАН ХУУЛЬЧ СОЛОНГО АЯНГА ЦАХИЛГААН ШУУРГА ХЯРУУ МАНАН НАРС ХАЙЛААС ШИНЭС ГАЦУУР БУРГАС САРНАЙ ВАНСЭМБЭРҮҮ ЧАЦАРГАНА НЭРС ГҮЗЭЭЛЗГЭНЭ ТАРВАС БЭЛЭГ МӨРӨӨДӨЛ ИТГЭЛ НАЙДВАР ХАЙР ЖАРГАЛ ИНЭЭД ХУРИМ ЗОЧИН ХӨРШ ГУДАМЖ ТАЛБАЙ ГҮҮР БУУДАЛ БАРИЛГА АСУУЛТ ХАРИУЛТ ДАСГАЛ',' ')) x on conflict(lang,word) do update set tier=excluded.tier;
insert into public.words(lang,word,tier) select 'mn', x, 3 from unnest(string_to_array('ХАРИУЦЛАГА ТЭНЦВЭР ХӨГЖИЛ БОЛОВСРОЛ СОЁЛ УЛАМЖЛАЛ ЭРХЧӨЛӨӨ ШУДАРГА ТӨЛӨВЛӨГӨӨ ЗОРИЛГО ЧАДВАР ТУРШЛАГА СУДАЛГАА НЭЭЛТ БҮТЭЭЛ ШИЙДВЭР НИЙГЭМ ҮЙЛДВЭР ХУДАЛДАА ТЭЭВЭР БАЙГАЛЬ КОМПЬЮТЕР САНСАР ГАРАГ ДЭЛХИЙ ДАЛАЙ АРАЛ ЦӨЛЖИЛТ ХҮРЭЭЛЭН ЗОХИОЛ ШҮЛЭГ ТУУЛЬ ҮЛГЭР ОНЬСОГО ТААВАР ЕРӨӨЛ МАГТААЛ ДОМОГ ДУРСГАЛ УРЛАГ БАРИМАЛ УРАЛДААН ТЭМЦЭЭН ЯЛАЛТ БАЯЛАГ ХҮНДЛЭЛ ТАЛАРХАЛ НӨХӨРЛӨЛ ТЭВЧЭЭР ЗОРИГ ӨРСӨЛДӨӨН НЭГДЭЛ АЖИГЛАЛТ ТООЦОО ХЭМЖЭЭ ДУРАН МИКРОСКОП ХӨДӨЛГҮҮР ЗАГВАР ХӨТӨЛБӨР СҮЛЖЭЭ МЭДЭЭЛЭЛ ХАРИЛЦАА ОРЧУУЛГА ТАЙЛБАР ЖИШЭЭ ШАЛГАЛТ ИРГЭН ХУУЛЬ ЕРӨНХИЙЛӨГЧ ТӨЛӨӨЛӨГЧ ГЭРЭЭ НҮҮДЭЛЧИН СОЁМБО ТАМГА ГЭРЭГЭ ХААН ХАТАН ЖАНЖИН ЦЭРЭГ ДАЙЧИН ДУУЛГА ӨРТӨӨ НИЙСЛЭЛ',' ')) x on conflict(lang,word) do update set tier=excluded.tier;

-- Англи үг: англи хэл сурч байгаа хүнд зориулав. 1 = анхан, 2 = суурь, 3 = дунд түвшний ойлгомжтой үг
--    Бичих хэлбэр: АНГЛИ зай монгол утга, хооронд нь | тэмдэг
delete from public.words where lang='en' and word in ('GAPYEAR','INSTAGRAM','STRATEGIES','INSTRUCTION');
insert into public.words(lang,word,tier,mn) select 'en', split_part(x,' ',1), 1, substr(x,strpos(x,' ')+1) from unnest(string_to_array('BOOK ном|SCHOOL сургууль|TEACHER багш|STUDENT сурагч|LESSON хичээл|FRIEND найз|FAMILY гэр бүл|MOTHER ээж|FATHER аав|SISTER эгч, дүү|BROTHER ах, дүү|BABY нялх хүүхэд|HOUSE байшин|ROOM өрөө|DOOR хаалга|WINDOW цонх|TABLE ширээ|CHAIR сандал|BED ор|CAT муур|DOG нохой|HORSE морь|SHEEP хонь|COW үнээ|BIRD шувуу|FISH загас|APPLE алим|BANANA гадил|ORANGE жүрж|BREAD талх|MILK сүү|WATER ус|TEA цай|RICE будаа|EGG өндөг|MEAT мах|SOUP шөл|SUN нар|MOON сар (тэнгэрийн)|STAR од|SKY тэнгэр|RAIN бороо|SNOW цас|WIND салхи|TREE мод|FLOWER цэцэг|RIVER гол|LAKE нуур|RED улаан|BLUE цэнхэр|GREEN ногоон|BLACK хар|WHITE цагаан|YELLOW шар|HAND гар|HEAD толгой|EYE нүд|NOSE хамар|MOUTH ам|FOOT хөл|HAPPY баяртай|SMALL жижиг|GOOD сайн|MUSIC хөгжим|BALL бөмбөг|GAME тоглоом|PHONE утас|CAR машин|BUS автобус|PEN үзэг|PAPER цаас|BAG цүнх|SHOES гутал|SHIRT цамц|HAT малгай|DAY өдөр|NIGHT шөнө|WEEK долоо хоног|MONTH сар (хугацаа)|YEAR жил|CITY хот|STREET гудамж|SHOP дэлгүүр|PARK цэцэрлэгт хүрээлэн|MONEY мөнгө|NAME нэр|ONE нэг|TWO хоёр|THREE гурав|FOUR дөрөв|FIVE тав|SEVEN долоо|EIGHT найм|TEN арав','|')) x on conflict(lang,word) do update set tier=excluded.tier, mn=excluded.mn;
insert into public.words(lang,word,tier,mn) select 'en', split_part(x,' ',1), 2, substr(x,strpos(x,' ')+1) from unnest(string_to_array('STUDY суралцах|LIBRARY номын сан|SCIENCE шинжлэх ухаан|HISTORY түүх|LANGUAGE хэл|NOTEBOOK дэвтэр|TRAVEL аялах|FUTURE ирээдүй|CAMEL тэмээ|EAGLE бүргэд|MOUNTAIN уул|WINTER өвөл|SPRING хавар|SUMMER зун|AUTUMN намар|GARDEN цэцэрлэг|OCEAN далай|FOREST ой|PLANET гараг|BRIDGE гүүр|CASTLE цайз|DOCTOR эмч|ARTIST уран бүтээлч|PATH жим|KITCHEN гал тогоо|BATHROOM угаалгын өрөө|BEDROOM унтлагын өрөө|BREAKFAST өглөөний цай|LUNCH өдрийн хоол|DINNER оройн хоол|POTATO төмс|TOMATO улаан лооль|CARROT лууван|ONION сонгино|CHEESE бяслаг|BUTTER цөцгийн тос|SUGAR элсэн чихэр|CHICKEN тахиа|COFFEE кофе|JUICE шүүс|RABBIT туулай|MONKEY сармагчин|LION арслан|TIGER бар|BEAR баавгай|WOLF чоно|MOUSE хулгана|ELEPHANT заан|ISLAND арал|BEACH далайн эрэг|WEATHER цаг агаар|CLOUD үүл|STORM шуурга|HOSPITAL эмнэлэг|AIRPORT нисэх буудал|STATION буудал|MARKET зах|HOTEL зочид буудал|MUSEUM музей|TICKET тасалбар|TRAIN галт тэрэг|PLANE онгоц|BICYCLE унадаг дугуй|DRIVER жолооч|NURSE сувилагч|FARMER фермер|SINGER дуучин|WRITER зохиолч|POLICE цагдаа|OFFICE оффис|PICTURE зураг|CAMERA камер|COMPUTER компьютер|LETTER захидал, үсэг|WORD үг|QUESTION асуулт|ANSWER хариулт|NUMBER тоо|STORY өгүүллэг|MOVIE кино|DANCE бүжиг|SPORT спорт|WINNER ялагч|BIRTHDAY төрсөн өдөр|PRESENT бэлэг|PARTY үдэшлэг|HOLIDAY амралт, баяр|MORNING өглөө|EVENING орой|MONDAY Даваа гараг|FRIDAY Баасан гараг|SUNDAY Ням гараг|JANUARY 1-р сар|AUGUST 8-р сар|COUNTRY улс орон|VILLAGE тосгон|WORLD дэлхий|JACKET хүрэм|DRESS даашинз|GLASSES нүдний шил|SHOULDER мөр|FINGER хуруу|HEART зүрх|STRONG хүчтэй|HUNGRY өлссөн|THIRSTY цангасан|TIRED ядарсан','|')) x on conflict(lang,word) do update set tier=excluded.tier, mn=excluded.mn;
insert into public.words(lang,word,tier,mn) select 'en', split_part(x,' ',1), 3, substr(x,strpos(x,' ')+1) from unnest(string_to_array('HAPPINESS аз жаргал|SUCCESS амжилт|KNOWLEDGE мэдлэг|GRADUATION төгсөлт|DREAM мөрөөдөл|HEALTH эрүүл мэнд|HABIT зуршил|IDEA санаа|PLAN төлөвлөгөө|GOAL зорилго|SKILL ур чадвар|PRACTICE дадлага|MISTAKE алдаа|EXAMPLE жишээ|PROBLEM асуудал|SOLUTION шийдэл|DECISION шийдвэр|CHANCE боломж|CHOICE сонголт|EXPERIENCE туршлага|EDUCATION боловсрол|UNIVERSITY их сургууль|EXERCISE дасгал|MEDICINE эм|CUSTOMER үйлчлүүлэгч|COMPANY компани|MANAGER менежер|MEETING уулзалт, хурал|BUSINESS бизнес|INTERVIEW ярилцлага|ENGINEER инженер|SCIENTIST эрдэмтэн|LAWYER хуульч|JOURNEY аялал|PASSPORT гадаад паспорт|LUGGAGE ачаа тээш|ADVENTURE адал явдал|CULTURE соёл|TRADITION уламжлал|FESTIVAL наадам, фестиваль|NATURE байгаль|ANIMAL амьтан|ENERGY эрчим хүч|CLIMATE уур амьсгал|DESERT цөл|VALLEY хөндий|WATERFALL хүрхрээ|TEMPERATURE температур|INTERNET интернэт|MESSAGE мессеж|WEBSITE вэб сайт|PASSWORD нууц үг|NEWSPAPER сонин|MAGAZINE сэтгүүл|LISTENING сонсох|READING унших|SPEAKING ярих|WRITING бичих|GRAMMAR хэлзүй|SENTENCE өгүүлбэр|MEANING утга|PROMISE амлалт|SECRET нууц|MEMORY ой санамж|SURPRISE гэнэтийн бэлэг|CONFIDENT өөртөө итгэлтэй|FRIENDLY найрсаг|PATIENT тэвчээртэй|HONEST үнэнч|BRAVE зоригтой|CAREFUL болгоомжтой|DANGEROUS аюултай|BEAUTIFUL үзэсгэлэнтэй|IMPORTANT чухал|DIFFERENT өөр, ялгаатай|INTERESTING сонирхолтой|NEIGHBOR хөрш|FRIENDSHIP нөхөрлөл|TOGETHER хамтдаа|FREEDOM эрх чөлөө','|')) x on conflict(lang,word) do update set tier=excluded.tier, mn=excluded.mn;


-- Б. Шинэ тоглоом. Хүснэгт 11x11-ээс томрохгүй (утсан дээр үсэг жижигрэхгүй). Оронд нь:
--    чиглэл, урвуу үг, төстэй үсэг, хуурамч эхлэл, далд үг, үгийн зэргээр хүндэрнэ. 5 дахь үе бүр арай амар.
create or replace function public.new_game(lv int default 1, lang text default 'en', pass uuid default null) returns json language plpgsql security definer set search_path='' as $$
declare ws text[]; g text[]; w text; v text; t int; d int; dr int; dc int; r int; c int; i int; p int; fits bool; done bool; gid uuid; sz int; cnt int; abc text; reached int;
 h int; dirs int; back float; sly float; fakes int; want int; hid int; mix text; shown text[]; clues text[]; tries int := 0;
begin
 delete from public.games where started < now()-interval '1 hour';
 delete from public.guest_passes where made < now()-interval '10 days'; -- 10 хоног тоглоогүй зочны ахиц устана
 perform public.limit_rate('new',40);
 -- Browser-оос ирсэн lv-д итгэхгүй. Зочны үеийг зөвхөн серверийн өгсөн тасалбараар (pass) тогтооно
 update public.guest_passes gp set made=now() where gp.id=pass returning gp.level into reached;
 if auth.uid() is null then
  lv := coalesce(reached,1);
  if lv>10 then raise exception 'Log in to play past level 10.'; end if;
 else
  if reached is not null then
   update public.profiles set level=least(reached,11) where id=auth.uid() and level=1;
   delete from public.guest_passes gp where gp.id=pass;
  end if;
  select level into lv from public.profiles where id=auth.uid();
 end if;
 if lang is distinct from 'mn' then lang := 'en'; end if;
 abc := case when lang='mn' then 'АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ' else 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' end;

 -- ХҮНДРЭЛИЙН ТОХИРГОО. h = хүндрэл. Амсхийх үе (5,10,15...) 3 үеийн өмнөхтэй адил
 h := case when lv%5=0 then lv-3 else lv end;
 sz    := least(8+(h-1)/4, 11);                                     -- хүснэгтийн тал: 8 -> 11
 cnt   := least(3+h/2, 10);                                         -- үгийн тоо: 3 -> 10
 dirs  := case when h<3 then 2 when h<6 then 3 else 4 end;          -- 2: хөндлөн, босоо. 3,4: ташуу нэмэгдэнэ
 back  := case when lang='en' or h<9 then 0 when h<14 then 0.25 else 0.5 end;    -- урвуу бичигдэх магадлал. Англид урвуугүй: зөв бичлэг тогтооход саад болно
 sly   := least(greatest(h-3,0)*0.08, 0.9);                         -- хоосон нүдэнд нуусан үгсийн үсгийг тавих хувь
 fakes := least(greatest(h-6,0)/2, 6);                              -- хуурамч эхлэл (БҮРГЭД -> БҮР)
 want  := case when h<5 then 1 when h<12 then 2 else 3 end;         -- үгийн зэрэг

 hid   := case when h<12 then 0 else least(h-10, cnt) end;                             -- далд үг: 12-р үеэс нэг нэгээр нэмэгдэнэ
 -- Нэг нь нөгөөгийнхөө дотор байдаг үгийг (НАР, НАРС) хамт сонгохгүй
 ws := '{}';
 for w in select wd.word from public.words wd where wd.lang=new_game.lang and length(wd.word) between 3 and sz
  order by -ln(1-random())/(case when wd.tier=want then 1 when wd.tier=want-1 then 0.35 else 0.02 end) loop
  if not exists(select 1 from unnest(ws) x where strpos(x,w)>0 or strpos(w,x)>0 or strpos(x,reverse(w))>0 or strpos(w,reverse(x))>0) then ws := ws||w; end if;
  exit when cardinality(ws)>=cnt;
 end loop;
 select array_agg(x order by length(x) desc) into ws from unnest(ws) x;
 loop
  g := array_fill(''::text, array[sz*sz]); done := true;
  foreach w in array ws loop
   fits := false; v := case when random()<back then reverse(w) else w end;
   for t in 1..300 loop
    d := floor(random()*dirs); dr := (array[0,1,1,-1])[d+1]; dc := (array[1,0,1,1])[d+1];
    r := floor(random()*sz); c := floor(random()*sz);
    continue when r+dr*(length(v)-1) not between 0 and sz-1 or c+dc*(length(v)-1) > sz-1;
    fits := true;
    for i in 0..length(v)-1 loop
     p := (r+dr*i)*sz+c+dc*i+1;
     if g[p] <> '' and g[p] <> substr(v,i+1,1) then fits := false; end if;
    end loop;
    if fits then
     for i in 0..length(v)-1 loop g[(r+dr*i)*sz+c+dc*i+1] := substr(v,i+1,1); end loop;
     exit;
    end if;
   end loop;
   done := done and fits;
   exit when not done;
  end loop;
  exit when done;
  tries := tries+1;
  if tries%30=0 and cardinality(ws)>3 then ws := ws[1:cardinality(ws)-1]; end if; -- багтахгүй бол хамгийн богиныг хасна
 end loop;
 -- Хуурамч эхлэл: хоосон нүдэнд үгийн эхний 3 үсгийг тавина
 for i in 1..fakes loop
  v := substr(ws[1+floor(random()*cardinality(ws))::int],1,3);
  for t in 1..60 loop
   d := floor(random()*dirs); dr := (array[0,1,1,-1])[d+1]; dc := (array[1,0,1,1])[d+1];
   r := floor(random()*sz); c := floor(random()*sz);
   continue when r+dr*2 not between 0 and sz-1 or c+dc*2 > sz-1;
   p := r*sz+c+1; tries := dr*sz+dc;
   if g[p]='' and g[p+tries]='' and g[p+tries*2]='' then
    g[p] := substr(v,1,1); g[p+tries] := substr(v,2,1); g[p+tries*2] := substr(v,3,1); exit;
   end if;
  end loop;
 end loop;
 mix := array_to_string(ws,'');
 for i in 1..sz*sz loop if g[i]='' then
  v := case when random()<sly then mix else abc end;
  g[i] := substr(v,1+floor(random()*length(v))::int,1);
 end if; end loop;
 -- Далд үгийг browser руу бүтнээр нь явуулахгүй: Х_____ (англи дээр монгол утгыг нь хамт)
 select array_agg(x order by random()) into ws from unnest(ws) x;
 hid := least(hid,cardinality(ws));
 select array_agg(case when a.n<=hid then rpad(left(a.x,1),length(a.x),'_') else a.x end order by a.n<=hid, a.x),
        array_agg(case when a.n<=hid then wd.mn end order by a.n<=hid, a.x)
  into shown, clues from unnest(ws) with ordinality a(x,n) left join public.words wd on wd.lang=new_game.lang and wd.word=a.x;
 insert into public.games(uid,words,grid,level) values(auth.uid(),ws,array_to_string(g,''),lv) returning id into gid;
 return json_build_object('id',gid,'words',shown,'clues',clues,'grid',array_to_string(g,''),'size',sz,'level',lv);
end $$;
-- В. Үг шалгах (8-р файлтай ижил, зөвхөн олсон үгийн монгол утгыг нэмж буцаана)
create or replace function public.guess(game uuid, a int, b int) returns json language plpgsql security definer set search_path='' as $$
declare gm public.games; dr int; dc int; sz int; n int; s text := ''; w text; secs int; ticket uuid;
begin
 perform public.limit_rate('guess',240);
 select * into gm from public.games where id=game for update;
 if gm.id is null or gm.uid is distinct from auth.uid() then raise exception 'Game expired. Start a new game.'; end if;
 sz := sqrt(length(gm.grid));
 if a is null or b is null or a not between 0 and sz*sz-1 or b not between 0 and sz*sz-1 then return '{}'; end if;
 dr := b/sz-a/sz; dc := b%sz-a%sz; n := greatest(abs(dr),abs(dc));
 if dr<>0 and dc<>0 and abs(dr)<>abs(dc) then return '{}'; end if;
 for i in 0..n loop s := s || substr(gm.grid,(a/sz+sign(dr)::int*i)*sz+a%sz+sign(dc)::int*i+1,1); end loop;
 select x into w from unnest(gm.words) x where (x=s or x=reverse(s)) and not x=any(gm.got) limit 1;
 if w is null then return '{}'; end if;
 update public.games set got=got||w where id=game;
 n := cardinality(gm.got)+1;
 if n<cardinality(gm.words) then return json_build_object('word',w,'mn',(select wd.mn from public.words wd where wd.lang='en' and wd.word=w),'found',n); end if;
 secs := floor(extract(epoch from now()-gm.started));
 -- Хүн ийм хурдан олох боломжгүй: үг тутамд дор хаяж 0.5 секунд
 if extract(epoch from now()-gm.started) < cardinality(gm.words)*0.5 then raise exception 'Too fast. Try again.'; end if;
 if gm.uid is not null then
  update public.profiles set level=greatest(level,gm.level+1) where id=gm.uid;
  insert into public.results as r(uid,level,best) values(gm.uid,gm.level,secs)
   on conflict(uid,level) do update set best=least(r.best,excluded.best);
 else
  insert into public.guest_passes(level) values(gm.level+1) returning id into ticket;
 end if;
 delete from public.games where id=game;
 return json_build_object('word',w,'mn',(select wd.mn from public.words wd where wd.lang='en' and wd.word=w),'found',n,'time',secs,'pass',ticket);
end $$;

revoke execute on function public.guess(uuid,int,int) from public;
grant execute on function public.guess(uuid,int,int) to anon, authenticated;
revoke execute on function public.new_game(integer,text,uuid) from public;
grant execute on function public.new_game(integer,text,uuid) to anon, authenticated;

notify pgrst, 'reload schema';
