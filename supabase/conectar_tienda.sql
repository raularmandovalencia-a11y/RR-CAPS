insert into public.productos
  (nombre, precio, stock, disponible, categoria, descripcion, promocion, imagen1, imagenes)
select v.nombre, v.precio, v.stock, v.stock > 0, 'importadas', '', '', v.foto, array[v.foto]
from (values
  ('CORTEZ FLOW ARTISTA',       60000, 1, 'https://drive.google.com/thumbnail?id=1nqSKh70YePRzIOHyypTHh2plu0PzNtbg&sz=w1000'),
  ('CORTEZ ESPECIAL',           60000, 0, 'https://drive.google.com/thumbnail?id=1QRhrEXCVKoZKEEH5PcSRASrqX84zTMyW&sz=w1000'),
  ('CORTEZ ROSA',               60000, 1, 'https://drive.google.com/thumbnail?id=1RisLMHd7PBFdrCSN6PmZ5-2fg80cLy8j&sz=w1000'),
  ('CORTEZ ROJO FLOW ARTISTAS', 60000, 1, 'https://drive.google.com/thumbnail?id=12zfPSxoA4DO3yHQjUk8nalG_v0Rrgkxc&sz=w1000'),
  ('CORTEZ CAFE CASUAL',        60000, 0, 'https://drive.google.com/thumbnail?id=1UpHBtvHgQ_w3a5vqiHIUBgu_MXp0xQbI&sz=w1000'),
  ('CORTEZ GRIS FLOW ARTISTA',  60000, 0, 'https://drive.google.com/thumbnail?id=1S6UPhi4G2LkCf983fPSs029mYvPZozPn&sz=w1000'),
  ('SHAN TEORY',                55000, 1, 'https://drive.google.com/thumbnail?id=16MeW-M-aiU38X7YgapQfRfb-VP5fGNK5&sz=w1000'),
  ('SHAN TEORY AZUL',           55000, 1, 'https://drive.google.com/thumbnail?id=1fGsQyOr7yivMtY5CcyrOpCq0bRTEWKKS&sz=w1000'),
  ('CHROME ROJA',               60000, 1, 'https://drive.google.com/thumbnail?id=1sS78D-x248EpRq-TrRPFPmRaUITcvTbG&sz=w1000')
) as v(nombre, precio, stock, foto)
where not exists (
  select 1 from public.productos p where upper(p.nombre) = upper(v.nombre)
);

alter table public.productos enable row level security;

drop policy if exists "productos lectura publica" on public.productos;
create policy "productos lectura publica" on public.productos
  for select using (true);

drop policy if exists "productos admin agrega" on public.productos;
create policy "productos admin agrega" on public.productos
  for insert to authenticated with check (true);

drop policy if exists "productos admin edita" on public.productos;
create policy "productos admin edita" on public.productos
  for update to authenticated using (true) with check (true);

drop policy if exists "productos admin borra" on public.productos;
create policy "productos admin borra" on public.productos
  for delete to authenticated using (true);
