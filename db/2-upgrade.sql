-- 2. Үе (level) нэмсэн. НЭГ удаа. Дахин ажиллуулбал хуучин new_game буцаж үүсээд алдаа гарна.
alter table public.profiles add column if not exists level int not null default 1;
alter table public.games add column if not exists level int not null default 1;
delete from public.games;
drop function if exists public.new_game();
create or replace function public.new_game(lv int default 1) returns json language plpgsql security definer set search_path='' as $$
declare ws text[]; g text[]; w text; t int; d int; dr int; dc int; r int; c int; i int; p int; fits bool; done bool; gid uuid; sz int; cnt int;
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
 select array_agg(x order by x) into ws from (select x from unnest(string_to_array('GAPYEAR GRADUATION HAPPINESS INSTAGRAM INSTRUCTION KNOWLEDGE PATH STRATEGIES STUDY TEACHER LIBRARY SCIENCE HISTORY STUDENT LANGUAGE NOTEBOOK FRIEND TRAVEL FUTURE SUCCESS',' ')) x where length(x)<=sz order by random() limit cnt) s;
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
 for i in 1..sz*sz loop if g[i]='' then g[i] := chr(65+floor(random()*26)::int); end if; end loop;
 insert into public.games(uid,words,grid,level) values(auth.uid(),ws,array_to_string(g,''),lv) returning id into gid;
 return json_build_object('id',gid,'words',ws,'grid',array_to_string(g,''),'size',sz,'level',lv);
end $$;

create or replace function public.guess(game uuid, a int, b int) returns json language plpgsql security definer set search_path='' as $$
declare gm public.games; dr int; dc int; sz int; n int; s text := ''; w text; secs int;
begin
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
 update public.profiles set level=greatest(level,gm.level+1) where id=gm.uid;
 delete from public.games where id=game;
 return json_build_object('word',w,'found',n,'time',secs);
end $$;

create or replace function public.top10() returns json language sql security definer set search_path='' as $$
 select coalesce(json_agg(t),'[]'::json) from (select name, level-1 as level from public.profiles where level>1 order by level desc limit 10) t $$;
