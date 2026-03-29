-- Last Call Melbourne — run in Supabase SQL Editor
-- Same-day deals for bars & restaurants (public read, writes via dashboard or future auth)

create table public.venues (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  suburb text not null,
  address text,
  slug text unique,
  created_at timestamptz not null default now()
);

create table public.deals (
  id uuid primary key default gen_random_uuid(),
  venue_id uuid not null references public.venues (id) on delete cascade,
  title text not null,
  description text,
  deal_type text not null
    check (deal_type in ('table', 'happy_hour', 'special', 'other')),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  status text not null default 'active'
    check (status in ('draft', 'active', 'expired')),
  image_url text,
  created_at timestamptz not null default now()
);

create index deals_active_ends_at on public.deals (ends_at desc)
  where status = 'active';

create index deals_venue_id on public.deals (venue_id);

alter table public.venues enable row level security;
alter table public.deals enable row level security;

-- Anonymous users can browse (consumer app)
create policy "Anyone can read venues"
  on public.venues for select
  using (true);

create policy "Anyone can read active future deals"
  on public.deals for select
  using (
    status = 'active'
    and ends_at > now()
  );

-- Posting: add Supabase Auth + policies for venue owners, or use service role from a trusted API route.

-- Optional seed (uncomment after tables exist)
/*
insert into public.venues (name, suburb, address, slug) values
  ('The Everleigh', 'Fitzroy', 'Level 1, 150-156 Gertrude St', 'the-everleigh'),
  ('Rooftop Bar', 'CBD', '252 Swanston St', 'rooftop-bar');

insert into public.deals (venue_id, title, description, deal_type, starts_at, ends_at, status)
select v.id,
  'Walk-in table for 2 — next 2 hours',
  'Corner booth freed up. First in, no booking.',
  'table',
  now(),
  now() + interval '3 hours',
  'active'
from public.venues v where v.slug = 'the-everleigh'
limit 1;
*/
