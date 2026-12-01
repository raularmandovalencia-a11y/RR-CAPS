alter table public.productos
  add column if not exists imagenes text[] not null default '{}';

update public.productos
set imagenes = array[imagen1]
where imagen1 is not null and imagen1 <> '' and cardinality(imagenes) = 0;

insert into storage.buckets (id, name, public)
values ('productos', 'productos', true)
on conflict (id) do update set public = true;

drop policy if exists "productos fotos lectura" on storage.objects;
create policy "productos fotos lectura" on storage.objects
  for select using (bucket_id = 'productos');

drop policy if exists "productos fotos subir" on storage.objects;
create policy "productos fotos subir" on storage.objects
  for insert to authenticated with check (bucket_id = 'productos');

drop policy if exists "productos fotos actualizar" on storage.objects;
create policy "productos fotos actualizar" on storage.objects
  for update to authenticated using (bucket_id = 'productos');

drop policy if exists "productos fotos borrar" on storage.objects;
create policy "productos fotos borrar" on storage.objects
  for delete to authenticated using (bucket_id = 'productos');
