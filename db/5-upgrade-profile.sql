-- 5. Profile цонхны мэдээлэл. 6-р файл үүнийг шинэчилсэн тул 6-гийн дараа дахин бүү ажиллуул.
create or replace function public.my_profile() returns json language sql security definer set search_path='' as $$
 select json_build_object('name',p.name,'level',p.level,'rank',
  case when p.level>1 then (select count(*)+1 from public.profiles o where o.level>p.level) end)
 from public.profiles p where p.id=auth.uid() $$;
