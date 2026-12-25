-- 1. Анхны хүснэгт, функцүүд. ЗӨВХӨН шинэ Supabase project дээр НЭГ удаа ажиллуулна.
create table public.profiles(id uuid primary key references auth.users on delete cascade, name text not null check(name ~ '^\w{3,16}$'), best int);
create unique index on public.profiles(lower(name));
create table public.games(id uuid primary key default gen_random_uuid(), uid uuid, words text[], grid text, got text[] default '{}', started timestamptz default now());
alter table public.profiles enable row level security;
alter table public.games enable row level security;
revoke all on public.profiles, public.games from anon, authenticated;

create function public.add_profile() returns trigger language plpgsql security definer set search_path='' as $$
begin insert into public.profiles(id,name) values(new.id, case when new.raw_app_meta_data->>'provider'='email' then new.raw_user_meta_data->>'name' else 'player_'||substr(replace(new.id::text,'-',''),1,8) end); return new; end $$;
create trigger add_profile after insert on auth.users for each row execute function public.add_profile();

create function public.new_game() returns json language plpgsql security definer set search_path='' as $$
declare ws text[]; g text[]; w text; t int; d int; dr int; dc int; r int; c int; i int; p int; fits bool; done bool; gid uuid;
begin
 delete from public.games where started < now()-interval '1 hour';
 select array_agg(x order by x) into ws from (select x from unnest(string_to_array('GAPYEAR GRADUATION HAPPINESS INSTAGRAM INSTRUCTION KNOWLEDGE PATH STRATEGIES STUDY TEACHER LIBRARY SCIENCE HISTORY STUDENT LANGUAGE NOTEBOOK FRIEND TRAVEL FUTURE SUCCESS',' ')) x order by random() limit 10) s;
 loop
  g := array_fill(''::text, array[225]); done := true;
  foreach w in array ws loop
   fits := false;
   for t in 1..300 loop
    d := floor(random()*4); dr := (array[0,1,1,-1])[d+1]; dc := (array[1,0,1,1])[d+1];
    r := floor(random()*15); c := floor(random()*15);
    continue when r+dr*(length(w)-1) not between 0 and 14 or c+dc*(length(w)-1) > 14;
    fits := true;
    for i in 0..length(w)-1 loop
     p := (r+dr*i)*15+c+dc*i+1;
     if g[p] <> '' and g[p] <> substr(w,i+1,1) then fits := false; end if;
    end loop;
    if fits then
     for i in 0..length(w)-1 loop g[(r+dr*i)*15+c+dc*i+1] := substr(w,i+1,1); end loop;
     exit;
    end if;
   end loop;
   done := done and fits;
  end loop;
  exit when done;
 end loop;
 for i in 1..225 loop if g[i]='' then g[i] := chr(65+floor(random()*26)::int); end if; end loop;
 insert into public.games(uid,words,grid) values(auth.uid(),ws,array_to_string(g,'')) returning id into gid;
 return json_build_object('id',gid,'words',ws,'grid',array_to_string(g,''));
end $$;

create function public.guess(game uuid, a int, b int) returns json language plpgsql security definer set search_path='' as $$
declare gm public.games; dr int; dc int; n int; s text := ''; w text; secs int;
begin
 select * into gm from public.games where id=game for update;
 if gm.id is null or gm.uid is distinct from auth.uid() then raise exception 'Game expired. Start a new game.'; end if;
 if a is null or b is null or a not between 0 and 224 or b not between 0 and 224 then return '{}'; end if;
 dr := b/15-a/15; dc := b%15-a%15; n := greatest(abs(dr),abs(dc));
 if dr<>0 and dc<>0 and abs(dr)<>abs(dc) then return '{}'; end if;
 for i in 0..n loop s := s || substr(gm.grid,(a/15+sign(dr)::int*i)*15+a%15+sign(dc)::int*i+1,1); end loop;
 select x into w from unnest(gm.words) x where (x=s or x=reverse(s)) and not x=any(gm.got) limit 1;
 if w is null then return '{}'; end if;
 update public.games set got=got||w where id=game;
 n := cardinality(gm.got)+1;
 if n<10 then return json_build_object('word',w,'found',n); end if;
 secs := floor(extract(epoch from now()-gm.started));
 update public.profiles set best=least(coalesce(best,secs),secs) where id=gm.uid;
 delete from public.games where id=game;
 return json_build_object('word',w,'found',n,'time',secs);
end $$;

create function public.top10() returns json language sql security definer set search_path='' as $$
 select coalesce(json_agg(t),'[]'::json) from (select name, best as time from public.profiles where best is not null order by best limit 10) t $$;
