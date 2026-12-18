-- MSAURADON: pedidos de amizade. Cole no SQL Editor do Supabase e clique em Run (uma vez só).
create table public.friends (
  id text primary key,
  a text not null,
  b text not null,
  status text not null default 'pending',
  created_by uuid default auth.uid()
);
alter table public.friends enable row level security;

create policy "ver amizades" on public.friends for select to authenticated using (true);
create policy "pedir amizade" on public.friends for insert to authenticated
  with check (exists (select 1 from public.characters c where c.id = a and c.owner = auth.uid()));
create policy "responder amizade" on public.friends for update to authenticated
  using (exists (select 1 from public.characters c where c.id = b and c.owner = auth.uid()))
  with check (exists (select 1 from public.characters c where c.id = b and c.owner = auth.uid()));
create policy "desfazer amizade" on public.friends for delete to authenticated
  using (exists (select 1 from public.characters c where c.id in (a, b) and c.owner = auth.uid()));

alter publication supabase_realtime add table public.friends;
