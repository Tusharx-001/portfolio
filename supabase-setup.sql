-- Portfolio backend: one JSON row + certificates bucket
create table if not exists public.portfolio_data (
  id int primary key,
  data jsonb not null,
  updated_at timestamptz default now()
);
alter table public.portfolio_data enable row level security;
drop policy if exists "public read" on public.portfolio_data;
create policy "public read" on public.portfolio_data for select using (true);
drop policy if exists "owner write" on public.portfolio_data;
create policy "owner write" on public.portfolio_data for all
  using ((auth.jwt() ->> 'email') = 'tushar.yadav.1607x@gmail.com')
  with check ((auth.jwt() ->> 'email') = 'tushar.yadav.1607x@gmail.com');
insert into public.portfolio_data (id, data) values (1, '{}'::jsonb)
  on conflict (id) do nothing;
insert into storage.buckets (id, name, public) values ('certificates','certificates',true)
  on conflict (id) do nothing;
drop policy if exists "cert public read" on storage.objects;
create policy "cert public read" on storage.objects for select using (bucket_id='certificates');
drop policy if exists "cert owner write" on storage.objects;
create policy "cert owner write" on storage.objects for all
  using (bucket_id='certificates' and (auth.jwt() ->> 'email') = 'tushar.yadav.1607x@gmail.com')
  with check (bucket_id='certificates' and (auth.jwt() ->> 'email') = 'tushar.yadav.1607x@gmail.com');
