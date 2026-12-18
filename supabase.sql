-- MSAURADON: cole tudo isto no SQL Editor do Supabase e clique em Run
create table public.characters (
  id text primary key,
  owner uuid not null default auth.uid() references auth.users(id) on delete cascade,
  nick text not null, username text not null unique, msg text default '',
  body text, hair text, style text, bangs text, acc text,
  photo text default '', status text default 'online', seen bigint default 0
);
create table public.groups (
  id text primary key, name text not null,
  members text[] not null default '{}', created_by uuid default auth.uid()
);
create table public.messages (
  id bigint generated always as identity primary key,
  room text not null, from_id text not null, ts bigint not null,
  text text, nudge boolean default false
);
create index on public.messages (room, ts desc);

alter table public.characters enable row level security;
alter table public.groups enable row level security;
alter table public.messages enable row level security;

create policy "ver personagens" on public.characters for select to authenticated using (true);
create policy "criar meu personagem" on public.characters for insert to authenticated with check (owner = auth.uid());
create policy "editar meu personagem" on public.characters for update to authenticated using (owner = auth.uid()) with check (owner = auth.uid());
create policy "apagar meu personagem" on public.characters for delete to authenticated using (owner = auth.uid());

create policy "ver grupos" on public.groups for select to authenticated using (true);
create policy "criar grupos" on public.groups for insert to authenticated with check (true);
create policy "editar grupos" on public.groups for update to authenticated using (true) with check (true);

create policy "ver mensagens" on public.messages for select to authenticated using (true);
create policy "enviar mensagens" on public.messages for insert to authenticated
  with check (exists (select 1 from public.characters c where c.id = from_id and c.owner = auth.uid()));

alter publication supabase_realtime add table public.characters, public.groups, public.messages;
