-- PARTIE 6 : avis des utilisateurs et index
begin;
create table if not exists avis(id bigint generated always as identity primary key, user_id uuid not null default auth.uid() references auth.users on delete cascade,
  note int not null check (note between 1 and 5), commentaire text check (length(commentaire) <= 1000), created_at timestamptz not null default now());
alter table avis enable row level security;
drop policy if exists "envoyer un avis" on avis;
create policy "envoyer un avis" on avis for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "lire les avis" on avis;
create policy "lire les avis" on avis for select to authenticated using (user_id = auth.uid() or exists (select 1 from admins where user_id = auth.uid()));
revoke all on avis from anon, authenticated;
grant select on avis to authenticated;
grant insert (note, commentaire) on avis to authenticated;

create index if not exists membres_user_idx on membres(user_id);
create index if not exists paiements_user_idx on paiements(user_id);
create index if not exists avis_user_idx on avis(user_id);
commit;
