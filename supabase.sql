-- Run this once in Supabase: SQL Editor > New query > paste > Run
-- BEFORE running: find and replace  YOUR_ADMIN_EMAIL  with the email you use to log in as admin (appears once).

create table if not exists public.faces (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 30),
  say text not null default '' check (char_length(say) <= 80),
  img text not null check (char_length(img) < 250000),
  created_at timestamptz not null default now()
);

alter table public.faces enable row level security;

-- everyone (guests on phones, the TV) can read and add faces
create policy "anyone can read faces"  on public.faces for select to anon, authenticated using (true);
create policy "anyone can add a face"  on public.faces for insert to anon, authenticated with check (true);
-- only YOUR admin account can delete (clear the wall)
create policy "admin can delete faces" on public.faces for delete to authenticated using ((auth.jwt() ->> 'email') = 'YOUR_ADMIN_EMAIL');

-- live updates to the wall
alter publication supabase_realtime add table public.faces;

-- Needed on newer Supabase projects: let the public roles use the table (the policies above still decide who can do what)
grant usage on schema public to anon, authenticated;
grant select, insert on public.faces to anon;
grant select, insert, delete on public.faces to authenticated;
