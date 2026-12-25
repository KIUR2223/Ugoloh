-- ============================================================
-- 6-р шинэчлэлт: давхардсан new_game засвар + давсан үе, шилдэг хугацаа
-- Supabase > SQL Editor дээр БҮТНЭЭР нь хуулж тавиад Run дарна.
-- Дахин ажиллуулсан ч аюулгүй. Хэрэглэгч, үе, нэр устахгүй.
-- Анхаар: 1-3-р файлыг дахин БИТГИЙ ажиллуул (хуучин функцийг буцааж үүсгэнэ).
-- ============================================================

-- 1. Хуучин new_game-үүдийг устгана. Зөвхөн new_game(lv, lang) үлдэнэ.
--    "Could not choose the best candidate function" алдааны шалтгаан энэ байсан.
drop function if exists public.new_game();
drop function if exists public.new_game(integer);

-- 2. Тоглогчийн нэрний дүрэм (4-р файлтай ижил)
alter table public.profiles drop constraint if exists profiles_name_check;
alter table public.profiles add constraint profiles_name_check check(name ~ '^[A-Za-z0-9_А-Яа-яЁёӨөҮү ]{3,16}$');

-- 3. Шинэ хэрэглэгч бүртгүүлэхэд profile автоматаар үүснэ.
--    Сонгосон нэр нь давхардсан эсвэл буруу бол бүртгэл унахгүй, түр нэр (player_...) авна.
create or replace function public.add_profile() returns trigger language plpgsql security definer set search_path='' as $$
declare tmp text := 'player_'||substr(replace(new.id::text,'-',''),1,8);
begin
 begin
  insert into public.profiles(id,name) values(new.id, case when new.raw_app_meta_data->>'provider'='email' then coalesce(new.raw_user_meta_data->>'name',tmp) else tmp end);
 exception when unique_violation or check_violation then
  insert into public.profiles(id,name) values(new.id,tmp);
 end;
 return new;
end $$;

-- 4. Өмнө бүртгүүлсэн ч profile нь үүсээгүй үлдсэн хүмүүст нөхөж үүсгэнэ
insert into public.profiles(id,name)
 select u.id,'player_'||substr(replace(u.id::text,'-',''),1,8) from auth.users u
 where not exists(select 1 from public.profiles p where p.id=u.id);

-- 5. Хэрэглэгч бүрийн давсан үе, хамгийн хурдан хугацаа (секундээр).
--    Вэбээс шууд уншиж, бичих эрхгүй. Зөвхөн доорх функцээр дамжина.
create table if not exists public.results(
 uid uuid not null references public.profiles on delete cascade,
 level int not null,
 best int not null,
 primary key(uid,level));
alter table public.results enable row level security;
revoke all on public.results from anon, authenticated;

-- 6. Үг таасныг шалгах. Үе дуусахад хугацааг сервер өөрөө бодож хадгална,
--    тиймээс тоглогч browser-оосоо хуурамч хугацаа явуулж чадахгүй.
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
 if gm.uid is not null then
  update public.profiles set level=greatest(level,gm.level+1) where id=gm.uid;
  insert into public.results as r(uid,level,best) values(gm.uid,gm.level,secs)
   on conflict(uid,level) do update set best=least(r.best,excluded.best);
 end if;
 delete from public.games where id=game;
 return json_build_object('word',w,'found',n,'time',secs);
end $$;

-- 7. Нэр унших, солих (4-р файлтай ижил)
create or replace function public.my_name() returns text language sql security definer set search_path='' as $$
 select name from public.profiles where id=auth.uid() $$;
create or replace function public.set_name(n text) returns text language plpgsql security definer set search_path='' as $$
begin
 update public.profiles set name=btrim(n) where id=auth.uid();
 return btrim(n);
exception
 when unique_violation then raise exception 'That name is taken.';
 when check_violation then raise exception 'Use 3-16 letters, numbers, spaces or _.';
end $$;

-- 8. Profile цонхны мэдээлэл: нэр, одоогийн үе, байр, үе бүрийн шилдэг хугацаа
create or replace function public.my_profile() returns json language sql security definer set search_path='' as $$
 select json_build_object('name',p.name,'level',p.level,
  'rank',case when p.level>1 then (select count(*)+1 from public.profiles o where o.level>p.level) end,
  'times',coalesce((select json_object_agg(r.level,r.best) from public.results r where r.uid=p.id),'{}'::json))
 from public.profiles p where p.id=auth.uid() $$;

-- 9. Supabase API-д функц өөрчлөгдсөнийг мэдэгдэнэ
notify pgrst, 'reload schema';
