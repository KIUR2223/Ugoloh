-- 7. Profile зураг. 6-р файлын ДАРАА ажиллуулна. Дахин ажиллуулсан ч аюулгүй.
-- Зургийг browser 256x256 болгож жижигрүүлээд явуулна (ойролцоогоор 10-30 KB).
-- Зөвхөн эзэн нь өөрийнхөө зургийг харна, солино, устгана.
alter table public.profiles add column if not exists avatar text;

create or replace function public.my_avatar() returns text language sql security definer set search_path='' as $$
 select avatar from public.profiles where id=auth.uid() $$;

-- img = null бол зургийг устгана
create or replace function public.set_avatar(img text) returns void language plpgsql security definer set search_path='' as $$
begin
 if auth.uid() is null then raise exception 'Log in first.'; end if;
 if img is not null and (length(img)>90000 or img !~ '^data:image/jpeg;base64,[A-Za-z0-9+/]+=*$') then raise exception 'Could not use this photo.'; end if;
 update public.profiles set avatar=img where id=auth.uid();
end $$;

notify pgrst, 'reload schema';
