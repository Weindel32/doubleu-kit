-- Spedizioni reali in "Analisi ordine" (Kit Builder v173).
-- La tabella "SpesaOrdine" è di Production Sheet (Prisma): qui si aggiunge solo
-- la scelta "a carico del cliente" e si aprono al Kit Builder le SOLE righe con
-- fase = 'Trasporti'. Le altre fasi restano invisibili e non scrivibili.
-- Production Sheet non è toccato: si collega come proprietario della tabella,
-- a cui la RLS non si applica.
begin;
set local lock_timeout = '5s';   -- se la tabella è occupata si ferma, non blocca Production Sheet

alter table public."SpesaOrdine"
  add column if not exists "aCaricoCliente" boolean not null default false;

create policy "Kit Builder legge trasporti" on public."SpesaOrdine"
  for select to authenticated
  using ((select public.is_app_user()) and fase = 'Trasporti');

create policy "Kit Builder inserisce trasporti" on public."SpesaOrdine"
  for insert to authenticated
  with check ((select public.is_app_user()) and fase = 'Trasporti');

create policy "Kit Builder modifica trasporti" on public."SpesaOrdine"
  for update to authenticated
  using ((select public.is_app_user()) and fase = 'Trasporti')
  with check ((select public.is_app_user()) and fase = 'Trasporti');

create policy "Kit Builder elimina trasporti" on public."SpesaOrdine"
  for delete to authenticated
  using ((select public.is_app_user()) and fase = 'Trasporti');

commit;

-- L'API deve vedere subito la colonna nuova
notify pgrst, 'reload schema';
