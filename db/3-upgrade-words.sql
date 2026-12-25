-- 3. Монгол, англи үгийн сан. Шинэ үг нэмэх бол insert мөрийн загвараар ТОМ үсгээр, 3-15 үсэгтэй нэмнэ.
create table if not exists public.words(lang text not null check(lang in ('en','mn')), word text not null check(word=upper(word) and word !~ '\s' and length(word) between 3 and 15), primary key(lang,word));
alter table public.words enable row level security;
revoke all on public.words from anon, authenticated;
insert into public.words select 'en', unnest(string_to_array('GAPYEAR GRADUATION HAPPINESS INSTAGRAM INSTRUCTION KNOWLEDGE PATH STRATEGIES STUDY TEACHER LIBRARY SCIENCE HISTORY STUDENT LANGUAGE NOTEBOOK FRIEND TRAVEL FUTURE SUCCESS BOOK SCHOOL LESSON HORSE CAMEL EAGLE SHEEP RIVER LAKE MOUNTAIN SKY SUN MOON STAR WIND RAIN SNOW FLOWER TREE WINTER SPRING SUMMER AUTUMN FAMILY MUSIC GARDEN OCEAN FOREST PLANET ORANGE BANANA WINDOW BRIDGE CASTLE DOCTOR ARTIST',' ')) on conflict do nothing;
insert into public.words select 'mn', unnest(string_to_array('НОМ СУРАГЧ БАГШ СУРГУУЛЬ ДЭВТЭР ХИЧЭЭЛ МЭДЛЭГ НАЙЗ АЯЛАЛ МОРЬ ТЭМЭЭ ХОНЬ ЯМАА ҮХЭР БҮРГЭД ТАЛ УУЛ ГОЛ НУУР ТЭНГЭР НАР САР САЛХИ БОРОО ЦАС ЦЭЦЭГ МОД ӨВӨЛ ХАВАР ЗУН НАМАР ИРЭЭДҮЙ АМЖИЛТ ЗАМ ХЭЛ ТҮҮХ УХААН ЭЭЖ ААВ ӨВӨӨ ЭМЭЭ АЙРАГ НААДАМ ХӨДӨӨ ТОГЛООМ ХӨГЖИМ ГЭРЭЛ БАЯР ХОТ ЦЭЦЭРЛЭГ',' ')) on conflict do nothing;
delete from public.games;
drop function if exists public.new_game(int);
create or replace function public.new_game(lv int default 1, lang text default 'en') returns json language plpgsql security definer set search_path='' as $$
declare ws text[]; g text[]; w text; t int; d int; dr int; dc int; r int; c int; i int; p int; fits bool; done bool; gid uuid; sz int; cnt int; abc text;
begin
 delete from public.games where started < now()-interval '1 hour';
 lv := greatest(coalesce(lv,1),1);
 if auth.uid() is null then
  if lv>10 then raise exception 'Log in to play past level 10.'; end if;
 else
  update public.profiles set level=least(lv,11) where id=auth.uid() and level=1;
  select level into lv from public.profiles where id=auth.uid();
 end if;
 sz := least(7+lv,15); cnt := least(2+lv,10);
 if lang is distinct from 'mn' then lang := 'en'; end if;
 abc := case when lang='mn' then 'АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ' else 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' end;
 select array_agg(word order by word) into ws from (select wd.word from public.words wd where wd.lang=new_game.lang and length(wd.word) between 3 and sz order by random() limit cnt) s;
 loop
  g := array_fill(''::text, array[sz*sz]); done := true;
  foreach w in array ws loop
   fits := false;
   for t in 1..300 loop
    d := floor(random()*4); dr := (array[0,1,1,-1])[d+1]; dc := (array[1,0,1,1])[d+1];
    r := floor(random()*sz); c := floor(random()*sz);
    continue when r+dr*(length(w)-1) not between 0 and sz-1 or c+dc*(length(w)-1) > sz-1;
    fits := true;
    for i in 0..length(w)-1 loop
     p := (r+dr*i)*sz+c+dc*i+1;
     if g[p] <> '' and g[p] <> substr(w,i+1,1) then fits := false; end if;
    end loop;
    if fits then
     for i in 0..length(w)-1 loop g[(r+dr*i)*sz+c+dc*i+1] := substr(w,i+1,1); end loop;
     exit;
    end if;
   end loop;
   done := done and fits;
  end loop;
  exit when done;
 end loop;
 for i in 1..sz*sz loop if g[i]='' then g[i] := substr(abc,1+floor(random()*length(abc))::int,1); end if; end loop;
 insert into public.games(uid,words,grid,level) values(auth.uid(),ws,array_to_string(g,''),lv) returning id into gid;
 return json_build_object('id',gid,'words',ws,'grid',array_to_string(g,''),'size',sz,'level',lv);
end $$;

