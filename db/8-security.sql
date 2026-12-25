-- 8. ХАМГААЛАЛТ. 7-р файлын ДАРАА бүтнээр нь ажиллуулна. Дахин ажиллуулсан ч аюулгүй.
-- Үүний дараа 1-6-р файлыг дахин БИТГИЙ ажиллуул (хамгаалалт буцаж алга болно).

-- А. Хурдны хязгаар: нэг хүн (эсвэл нэг IP) минутад хэдэн удаа дуудаж болох вэ.
--    IP хаягийг ил хадгалахгүй, зөвхөн hash хэлбэрээр 10 минут хадгална.
create table if not exists public.rate_hits(who text, act text, slot timestamptz, n int not null default 1, primary key(who,act,slot));
alter table public.rate_hits enable row level security;
revoke all on public.rate_hits from anon, authenticated;

create or replace function public.limit_rate(what text, max_n int) returns void language plpgsql security definer set search_path='' as $$
declare h json; k text; c int; top int := max_n;
begin
 k := auth.uid()::text;
 if k is null then
  h := nullif(current_setting('request.headers',true),'')::json;
  k := md5(coalesce(h->>'cf-connecting-ip',split_part(h->>'x-forwarded-for',',',1),'none'));
  top := max_n*5; -- Нэг сургууль, оффисын зочид нэг IP-тэй байж болно
 end if;
 delete from public.rate_hits where slot < now()-interval '10 minutes';
 insert into public.rate_hits as r(who,act,slot) values(k,what,date_trunc('minute',now()))
  on conflict(who,act,slot) do update set n=r.n+1 returning r.n into c;
 if c>top then raise exception 'Too many requests. Wait a minute.'; end if;
end $$;

-- Б. Зочны ахицын тасалбар. Үе давахад сервер өгнө. Үүнгүйгээр "би 10-р үед байгаа" гэж худлаа хэлж болохгүй.
create table if not exists public.guest_passes(id uuid primary key default gen_random_uuid(), level int not null, made timestamptz not null default now());
alter table public.guest_passes enable row level security;
revoke all on public.guest_passes from anon, authenticated;

-- В. Шинэ тоглоом. Хуучин хувилбаруудыг эхлээд устгана (давхардвал алдаа гардаг)
drop function if exists public.new_game();
drop function if exists public.new_game(integer);
drop function if exists public.new_game(integer,text);
create or replace function public.new_game(lv int default 1, lang text default 'en', pass uuid default null) returns json language plpgsql security definer set search_path='' as $$
declare ws text[]; g text[]; w text; t int; d int; dr int; dc int; r int; c int; i int; p int; fits bool; done bool; gid uuid; sz int; cnt int; abc text; reached int;
begin
 delete from public.games where started < now()-interval '1 hour';
 delete from public.guest_passes where made < now()-interval '90 days';
 perform public.limit_rate('new',40);
 -- Browser-оос ирсэн lv-д итгэхгүй. Зочны үеийг зөвхөн серверийн өгсөн тасалбараар (pass) тогтооно
 select gp.level into reached from public.guest_passes gp where gp.id=pass;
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

-- Г. Үг шалгах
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
 if n<cardinality(gm.words) then return json_build_object('word',w,'found',n); end if;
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
 return json_build_object('word',w,'found',n,'time',secs,'pass',ticket);
end $$;

-- Д. Нэр, зураг солихыг хязгаарлана
create or replace function public.set_name(n text) returns text language plpgsql security definer set search_path='' as $$
begin
 if auth.uid() is null then raise exception 'Log in first.'; end if;
 perform public.limit_rate('name',10);
 update public.profiles set name=btrim(n) where id=auth.uid();
 return btrim(n);
exception
 when unique_violation then raise exception 'That name is taken.';
 when check_violation then raise exception 'Use 3-16 letters, numbers, spaces or _.';
end $$;
create or replace function public.set_avatar(img text) returns void language plpgsql security definer set search_path='' as $$
begin
 if auth.uid() is null then raise exception 'Log in first.'; end if;
 perform public.limit_rate('photo',10);
 if img is not null and (length(img)>90000 or img !~ '^data:image/jpeg;base64,[A-Za-z0-9+/]+=*$') then raise exception 'Could not use this photo.'; end if;
 update public.profiles set avatar=img where id=auth.uid();
end $$;

-- Е. Эрх: эхлээд бүгдийг хаагаад, хэрэгтэйг нь л нээнэ
revoke execute on all functions in schema public from public, anon, authenticated;
grant execute on function public.new_game(integer,text,uuid), public.guess(uuid,int,int), public.top10() to anon, authenticated;
grant execute on function public.my_name(), public.set_name(text), public.my_profile(), public.my_avatar(), public.set_avatar(text) to authenticated;

notify pgrst, 'reload schema';
