-- 10. МОНГОЛ ҮГИЙН АНГЛИ УТГА. 9-р файлын ДАРАА бүтнээр нь ажиллуулна. Дахин ажиллуулсан ч аюулгүй.
-- Хэрэглэгч, үе, хугацаа устахгүй. Үүний дараа 8 эсвэл 9-р файлыг дахин ажиллуулбал энэ файлыг ч дахин ажиллуул.

-- А. Утга. Шинэ үг нэмэх бол эхлээд 9-р файлын загвараар үгээ нэмээд, энд МОНГОЛ зай англи утга хэлбэрээр бичнэ, хооронд нь | тэмдэг
alter table public.words add column if not exists en text;
update public.words wd set en=substr(x,strpos(x,' ')+1) from unnest(string_to_array('НОМ book|БАГШ teacher|СУРАГЧ student|ДЭВТЭР notebook|НАЙЗ friend|МОРЬ horse|ТЭМЭЭ camel|ХОНЬ sheep|ЯМАА goat|ҮХЭР cattle|УУЛ mountain|ГОЛ river|НУУР lake|ТЭНГЭР sky|НАР sun|САР moon, month|САЛХИ wind|БОРОО rain|ЦАС snow|ЦЭЦЭГ flower|МОД tree|ӨВӨЛ winter|ХАВАР spring|ЗУН summer|НАМАР autumn|ЗАМ road|ХЭЛ language, tongue|ЭЭЖ mother|ААВ father|ӨВӨӨ grandfather|ЭМЭЭ grandmother|БАЯР holiday, joy|ХОТ city|ТАЛ steppe|ТОГЛООМ game, toy|ЭГЧ older sister|ДҮҮ younger sibling|ХҮҮ son, boy|ОХИН daughter, girl|ГЭР home, yurt|ХААЛГА door|ЦОНХ window|ШИРЭЭ table|САНДАЛ chair|ДЭР pillow|АЯГА cup|ТАВАГ plate|ХАЛБАГА spoon|СЭРЭЭ fork|ХУТГА knife|ТОГОО pot|МАХ meat|СҮҮ milk|ЦАЙ tea|ТАЛХ bread|БУДАА rice|ГУРИЛ flour|ДАВС salt|АЛИМ apple|ТӨМС potato|ЛУУВАН carrot|СОНГИНО onion|БАЙЦАА cabbage|ӨНДӨГ egg|НОХОЙ dog|МУУР cat|ЗАГАС fish|ШУВУУ bird|ТАХИА chicken|ГАХАЙ pig|ЧОНО wolf|ҮНЭГ fox|ТУУЛАЙ rabbit|БААВГАЙ bear|БАР tiger|ЗААН elephant|МОГОЙ snake|ГАР hand|ХӨЛ foot, leg|НҮД eye|ЧИХ ear|ХАМАР nose|ШҮД tooth|ТОЛГОЙ head|ЗҮРХ heart|ХУРУУ finger|МАЛГАЙ hat|ГУТАЛ shoes|ӨМД trousers|ЦАМЦ shirt|БЭЭЛИЙ gloves|УЛААН red|ЦЭНХЭР blue|НОГООН green|ШАР yellow|ЦАГААН white|ХАР black|МАШИН car|АВТОБУС bus|ОНГОЦ plane|ДУГУЙ wheel, bicycle|УТАС phone|ЦАГ clock, hour|ЗУРАГ picture|ДУУ song|БӨМБӨГ ball|ХАНА wall|ГАЛ fire|ЧУЛУУ stone|ЭЛС sand|ҮҮЛ cloud|МӨС ice|БҮРГЭД eagle|СУРГУУЛЬ school|ХИЧЭЭЛ lesson|МЭДЛЭГ knowledge|АЯЛАЛ travel, trip|ИРЭЭДҮЙ future|АМЖИЛТ success|ТҮҮХ history|УХААН mind, wisdom|АЙРАГ fermented mare''s milk|НААДАМ Naadam festival|ХӨДӨӨ countryside|ХӨГЖИМ music|ГЭРЭЛ light|ЦЭЦЭРЛЭГ garden, kindergarten|БУУЗ steamed dumplings|ХУУШУУР fried meat pie|ЦУЙВАН fried noodles|ААРУУЛ dried curd|БООРЦОГ fried dough|ӨРӨМ clotted cream|ЭЭЗГИЙ roasted curd|ТАРАГ yogurt|БЯСЛАГ cheese|ХОРХОГ meat cooked with hot stones|БАНШ small dumplings|ДЭЭЛ Mongolian robe|ХАНТААЗ vest|ХӨӨМИЙ throat singing|ТООНО yurt roof ring|БАГАНА pillar|ЭСГИЙ felt|ЭМЭЭЛ saddle|ХАЗААР bridle|ТАШУУР whip|УУРГА lasso pole|ШАГАЙ ankle bone|АРСЛАН lion|НАЧИН peregrine falcon|ГАРЬД garuda, mythical bird|НҮҮДЭЛ nomadic move|МАЛЧИН herder|ХАДАГ ceremonial scarf|ОВОО sacred stone pile|ХӨӨРӨГ snuff bottle|ГОВЬ Gobi, semi-desert|ТАЙГА taiga forest|ХӨНДИЙ valley|БУЛАГ spring (water)|АРШААН mineral spring|НУТАГ homeland|ИРВЭС snow leopard|АРГАЛЬ argali, wild sheep|ЯНГИР ibex|ЗЭЭР gazelle|ТАХЬ Przewalski''s horse|ХУЛАН wild ass|МАНУУЛ Pallas''s cat|МАЗААЛАЙ Gobi bear|ТАРВАГА marmot|ЗАРАА hedgehog|ХЭРЭМ squirrel, wall|ТОГОРУУ crane (bird)|ГАЛУУ goose|НУГАС duck|ШОНХОР falcon|ХАРЦАГА hawk|ЭРВЭЭХЭЙ butterfly|ЗӨГИЙ bee|ШОРГООЛЖ ant|ЭМНЭЛЭГ hospital|ДЭЛГҮҮР shop|МУЗЕЙ museum|ТЕАТР theatre|КИНО movie|ЗАХИДАЛ letter|СОНИН newspaper|СЭТГҮҮЛ magazine|ТОЛЬ mirror, dictionary|БИЧИГ writing, script|ҮСЭГ letter (alphabet)|ЗУРААЧ painter|ЖОЛООЧ driver|ТОГООЧ cook|ЭМЧ doctor|БАРИЛГАЧИН builder|ИНЖЕНЕР engineer|ЗОХИОЛЧ writer|ДУУЧИН singer|ЖҮЖИГЧИН actor|ТАМИРЧИН athlete|НИСГЭГЧ pilot|ЦАГДАА police officer|ОЮУТАН university student|ХУУЛЬЧ lawyer|СОЛОНГО rainbow|АЯНГА lightning|ЦАХИЛГААН electricity|ШУУРГА storm|ХЯРУУ frost|МАНАН fog|НАРС pine|ХАЙЛААС elm|ШИНЭС larch|ГАЦУУР spruce|БУРГАС willow|САРНАЙ rose|ВАНСЭМБЭРҮҮ snow lotus|ЧАЦАРГАНА sea buckthorn|НЭРС blueberry|ГҮЗЭЭЛЗГЭНЭ strawberry|ТАРВАС watermelon|БЭЛЭГ gift|МӨРӨӨДӨЛ dream|ИТГЭЛ trust|НАЙДВАР hope|ХАЙР love|ЖАРГАЛ happiness|ИНЭЭД laughter|ХУРИМ wedding|ЗОЧИН guest|ХӨРШ neighbor|ГУДАМЖ street|ТАЛБАЙ square, field|ГҮҮР bridge|БУУДАЛ station, hotel|БАРИЛГА building|АСУУЛТ question|ХАРИУЛТ answer|ДАСГАЛ exercise|ХАРИУЦЛАГА responsibility|ТЭНЦВЭР balance|ХӨГЖИЛ development|БОЛОВСРОЛ education|СОЁЛ culture|УЛАМЖЛАЛ tradition|ЭРХЧӨЛӨӨ freedom|ШУДАРГА honest, fair|ТӨЛӨВЛӨГӨӨ plan|ЗОРИЛГО goal|ЧАДВАР skill|ТУРШЛАГА experience|СУДАЛГАА research|НЭЭЛТ discovery, opening|БҮТЭЭЛ creation, work|ШИЙДВЭР decision|НИЙГЭМ society|ҮЙЛДВЭР factory|ХУДАЛДАА trade|ТЭЭВЭР transport|БАЙГАЛЬ nature|КОМПЬЮТЕР computer|САНСАР space|ГАРАГ planet|ДЭЛХИЙ world, Earth|ДАЛАЙ sea|АРАЛ island|ЦӨЛЖИЛТ desertification|ХҮРЭЭЛЭН institute|ЗОХИОЛ literary work|ШҮЛЭГ poem|ТУУЛЬ epic|ҮЛГЭР fairy tale|ОНЬСОГО riddle|ТААВАР puzzle|ЕРӨӨЛ blessing, wish|МАГТААЛ praise, ode|ДОМОГ legend|ДУРСГАЛ souvenir, memory|УРЛАГ art|БАРИМАЛ sculpture|УРАЛДААН race, contest|ТЭМЦЭЭН competition|ЯЛАЛТ victory|БАЯЛАГ wealth|ХҮНДЛЭЛ respect|ТАЛАРХАЛ gratitude|НӨХӨРЛӨЛ friendship|ТЭВЧЭЭР patience|ЗОРИГ courage|ӨРСӨЛДӨӨН rivalry, competition|НЭГДЭЛ union|АЖИГЛАЛТ observation|ТООЦОО calculation|ХЭМЖЭЭ size, measure|ДУРАН binoculars, telescope|МИКРОСКОП microscope|ХӨДӨЛГҮҮР engine|ЗАГВАР model, design|ХӨТӨЛБӨР program|СҮЛЖЭЭ network|МЭДЭЭЛЭЛ information|ХАРИЛЦАА relationship, communication|ОРЧУУЛГА translation|ТАЙЛБАР explanation|ЖИШЭЭ example|ШАЛГАЛТ exam|ИРГЭН citizen|ХУУЛЬ law|ЕРӨНХИЙЛӨГЧ president|ТӨЛӨӨЛӨГЧ representative|ГЭРЭЭ contract|НҮҮДЭЛЧИН nomad|СОЁМБО Soyombo symbol|ТАМГА stamp, seal|ГЭРЭГЭ Mongol envoy''s pass|ХААН khan, king|ХАТАН queen|ЖАНЖИН general|ЦЭРЭГ soldier|ДАЙЧИН warrior|ДУУЛГА helmet|ӨРТӨӨ relay station|НИЙСЛЭЛ capital city','|')) x where wd.lang='mn' and wd.word=split_part(x,' ',1);

-- Б. Үг шалгах (9-р файлынхтай ижил, олсон монгол үгийн англи утгыг en талбарт нэмж буцаана)
create or replace function public.guess(game uuid, a int, b int) returns json language plpgsql security definer set search_path='' as $$
declare gm public.games; dr int; dc int; sz int; n int; s text := ''; w text; secs int; ticket uuid; tr record;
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
 select wd.mn,wd.en into tr from public.words wd where wd.word=w;
 if n<cardinality(gm.words) then return json_build_object('word',w,'mn',tr.mn,'en',tr.en,'found',n); end if;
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
 return json_build_object('word',w,'mn',tr.mn,'en',tr.en,'found',n,'time',secs,'pass',ticket);
end $$;

revoke execute on function public.guess(uuid,int,int) from public;
grant execute on function public.guess(uuid,int,int) to anon, authenticated;

notify pgrst, 'reload schema';
