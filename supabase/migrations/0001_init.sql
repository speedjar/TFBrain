-- =====================================================================
-- Treeficus Brain: initial database schema (Supabase / PostgreSQL)
-- Run once in Supabase Dashboard > SQL Editor.
--
-- Design rules
--  * One table per app collection; ids are the app's own text ids so existing
--    JSON data imports unchanged and links between records keep working.
--  * Every row has owner_id (the signed-in user), created_at, updated_at.
--  * Row Level Security: a row is visible only to its owner AND only if the
--    signed-in Google email is listed in public.allowed_users.
--  * Foreign keys use ON DELETE SET NULL so deleting a client never deletes
--    its invoices, tasks or sessions.
--  * Column naming: snake_case of the app field, with these exceptions
--    (reserved words or clearer names):
--      proposals.to        -> addressed_to      expenses.desc     -> description
--      sessions.start/end  -> start_time/end_time
--      faqs.order          -> sort_order        activities.date   -> occurred_at
--      activities.text     -> content           activities.ref    -> ref_type + ref_id
--      reference fields get an _id suffix (client -> client_id, interest -> interest_id)
-- =====================================================================

-- ---------- helpers ----------
create table if not exists public.allowed_users (
  email text primary key
);
alter table public.allowed_users enable row level security;   -- no policies: not reachable through the API

create or replace function public.is_allowed_user()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.allowed_users
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;
revoke all on function public.is_allowed_user() from public, anon;
grant execute on function public.is_allowed_user() to authenticated;

create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ---------- core tables ----------
create table if not exists public.programs (
  id          text primary key,
  owner_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  name        text not null,
  category    text,
  duration    text,
  mode        text,
  audience    text,
  price       numeric,
  outline     text
);

create table if not exists public.clients (
  id              text primary key,
  owner_id        uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  name            text not null,
  type            text,
  contact         text,
  role            text,
  email           text,
  phone           text,
  city            text,
  industry        text,
  status          text,
  next_follow_up  date,
  tags            text,
  notes           text
);

create table if not exists public.leads (
  id              text primary key,
  owner_id        uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  name            text not null,
  org             text,
  type            text,
  source          text,
  email           text,
  phone           text,
  interest_id     text references public.programs(id) on delete set null,
  value           numeric,
  stage           text,
  next_follow_up  date,
  notes           text,
  client_id       text references public.clients(id) on delete set null
);

create table if not exists public.proposals (
  id            text primary key,
  owner_id      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  title         text not null,
  client_id     text references public.clients(id) on delete set null,
  lead_id       text references public.leads(id) on delete set null,
  addressed_to  text,
  program_id    text references public.programs(id) on delete set null,
  date          date,
  valid_until   date,
  status        text,
  duration      text,
  mode          text,
  pax           numeric,
  venue         text,
  audience      text,
  intro         text,
  objectives    text,
  agenda        text,
  method        text,
  outcomes      text,
  pricing       text,
  tax           numeric,
  terms         text,
  notes         text
);

create table if not exists public.sessions (
  id          text primary key,
  owner_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  title       text not null,
  client_id   text references public.clients(id) on delete set null,
  program_id  text references public.programs(id) on delete set null,
  date        date,
  start_time  text,
  end_time    text,
  mode        text,
  venue       text,
  pax         numeric,
  fee         numeric,
  status      text,
  score       numeric,
  prep        text,
  feedback    text
);

create table if not exists public.invoices (
  id          text primary key,
  owner_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  number      text not null,
  client_id   text references public.clients(id) on delete set null,
  session_id  text references public.sessions(id) on delete set null,
  amount      numeric,
  issued      date,
  due         date,
  status      text,
  paid_date   date,
  notes       text
);

create table if not exists public.tasks (
  id           text primary key,
  owner_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  title        text not null,
  due          date,
  priority     text,
  category     text,          -- shown as "Departments" in the app
  status       text,
  repeat       text,
  done_on      date,
  lead_id      text references public.leads(id) on delete set null,
  client_id    text references public.clients(id) on delete set null,
  proposal_id  text references public.proposals(id) on delete set null,
  session_id   text references public.sessions(id) on delete set null,
  notes        text
);

create table if not exists public.expenses (
  id           text primary key,
  owner_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  date         date,
  description  text not null,
  category     text,
  amount       numeric
);

create table if not exists public.notes (
  id          text primary key,
  owner_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  title       text not null,
  tag         text,
  date        date,
  body        text
);

create table if not exists public.faqs (
  id          text primary key,
  owner_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  question    text not null,
  answer      text,
  topic       text,
  sort_order  numeric
);

-- activity log for leads and clients (polymorphic link, so no foreign key)
create table if not exists public.activities (
  id           text primary key,
  owner_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  ref_type     text not null check (ref_type in ('leads', 'clients')),
  ref_id       text not null,
  occurred_at  timestamptz not null default now(),
  type         text,
  content      text
);

-- ---------- roadmap ----------
create table if not exists public.roadmap_groups (
  id          text primary key,
  owner_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  name        text not null,
  color       text,
  collapsed   boolean not null default false,
  position    integer not null default 0
);

create table if not exists public.roadmap_items (
  id           text primary key,
  owner_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  group_id     text not null references public.roadmap_groups(id) on delete cascade,
  name         text not null,
  mode         text not null default 'span' check (mode in ('count', 'span')),
  unit         text,
  status       text,
  progress     numeric not null default 0,
  start_month  text check (start_month is null or start_month ~ '^\d{4}-\d{2}$'),
  end_month    text check (end_month   is null or end_month   ~ '^\d{4}-\d{2}$'),
  notes        text,
  position     integer not null default 0
);

-- one row per item per month (plan = target, actual = result)
create table if not exists public.roadmap_entries (
  item_id     text not null references public.roadmap_items(id) on delete cascade,
  month       text not null check (month ~ '^\d{4}-\d{2}$'),
  owner_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  plan        numeric,
  actual      numeric,
  primary key (item_id, month)
);

-- ---------- settings (one row per owner) ----------
create table if not exists public.settings (
  owner_id        uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  updated_at      timestamptz not null default now(),
  org             text,
  currency        text,
  inv_prefix      text,
  theme           text,
  target          numeric,
  last_backup     timestamptz,
  faq_seeded      boolean not null default false,
  website         text,
  email           text,
  phone           text,
  signatory       text,
  roadmap_start   text,
  roadmap_months  integer
);

-- ---------- indexes ----------
create index if not exists leads_stage_idx        on public.leads (stage);
create index if not exists leads_followup_idx     on public.leads (next_follow_up);
create index if not exists leads_client_idx       on public.leads (client_id);
create index if not exists clients_followup_idx   on public.clients (next_follow_up);
create index if not exists sessions_date_idx      on public.sessions (date);
create index if not exists sessions_client_idx    on public.sessions (client_id);
create index if not exists invoices_status_idx    on public.invoices (status, due);
create index if not exists invoices_client_idx    on public.invoices (client_id);
create index if not exists tasks_due_idx          on public.tasks (due, status);
create index if not exists tasks_lead_idx         on public.tasks (lead_id);
create index if not exists tasks_client_idx       on public.tasks (client_id);
create index if not exists activities_ref_idx     on public.activities (ref_type, ref_id);
create index if not exists roadmap_items_group_idx on public.roadmap_items (group_id);

-- ---------- security: RLS, grants, updated_at triggers ----------
do $$
declare t text;
begin
  foreach t in array array[
    'programs','clients','leads','proposals','sessions','invoices','tasks','expenses',
    'notes','faqs','activities','roadmap_groups','roadmap_items','roadmap_entries','settings'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on table public.%I from anon', t);
    execute format('grant select, insert, update, delete on table public.%I to authenticated', t);
    execute format('drop policy if exists owner_only on public.%I', t);
    execute format(
      'create policy owner_only on public.%I for all to authenticated
         using (owner_id = auth.uid() and public.is_allowed_user())
         with check (owner_id = auth.uid() and public.is_allowed_user())', t);
    execute format('drop trigger if exists set_updated_at on public.%I', t);
    execute format(
      'create trigger set_updated_at before update on public.%I
         for each row execute function public.set_updated_at()', t);
  end loop;
end $$;
