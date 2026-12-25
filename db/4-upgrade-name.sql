-- 4. Тоглогчийн нэр солих.
alter table public.profiles drop constraint if exists profiles_name_check;
alter table public.profiles add constraint profiles_name_check check(name ~ '^[A-Za-z0-9_А-Яа-яЁёӨөҮү ]{3,16}$');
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
