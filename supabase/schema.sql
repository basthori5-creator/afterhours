-- AFTERHOURS initial production schema for Supabase (PostgreSQL)
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Wanderer' check (char_length(display_name) between 1 and 32),
  avatar_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.locations (
  id text primary key,
  title text not null,
  subtitle text not null,
  description text not null,
  fragment text not null,
  lore text not null,
  sort_order int not null default 0,
  published boolean not null default true
);

create table if not exists public.discoveries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  location_id text not null references public.locations(id) on delete cascade,
  discovered_at timestamptz not null default now(),
  unique(user_id, location_id)
);

create table if not exists public.wall_posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid references auth.users(id) on delete set null,
  guest_token text,
  display_name text not null default 'Wanderer',
  body text not null check (char_length(body) between 1 and 500),
  parent_id uuid references public.wall_posts(id) on delete cascade,
  status text not null default 'published' check (status in ('published','hidden','removed')),
  created_at timestamptz not null default now(),
  check (author_id is not null or guest_token is not null)
);

create table if not exists public.reactions (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.wall_posts(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  guest_token text,
  kind text not null default 'star' check (kind in ('star','wonder')),
  created_at timestamptz not null default now(),
  check (user_id is not null or guest_token is not null)
);

create table if not exists public.riddles (
  id uuid primary key default gen_random_uuid(),
  question text not null,
  answer_hash text not null,
  hint text,
  reward text not null,
  active_date date unique not null
);

create table if not exists public.riddle_solves (
  id uuid primary key default gen_random_uuid(),
  riddle_id uuid not null references public.riddles(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  guest_token text,
  solved_at timestamptz not null default now(),
  check (user_id is not null or guest_token is not null)
);

alter table public.profiles enable row level security;
alter table public.locations enable row level security;
alter table public.discoveries enable row level security;
alter table public.wall_posts enable row level security;
alter table public.reactions enable row level security;
alter table public.riddles enable row level security;
alter table public.riddle_solves enable row level security;

create policy "profiles are publicly readable" on public.profiles for select using (true);
create policy "users create own profile" on public.profiles for insert with check (auth.uid() = id);
create policy "users update own profile" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);
create policy "published locations are public" on public.locations for select using (published = true);
create policy "users read own discoveries" on public.discoveries for select using (auth.uid() = user_id);
create policy "users add own discoveries" on public.discoveries for insert with check (auth.uid() = user_id);
create policy "published wall posts are public" on public.wall_posts for select using (status = 'published');
create policy "signed-in users create own wall posts" on public.wall_posts for insert with check (auth.uid() = author_id);
create policy "authors can remove own posts" on public.wall_posts for update using (auth.uid() = author_id) with check (auth.uid() = author_id);
create policy "reactions are public" on public.reactions for select using (true);
create policy "users add own reactions" on public.reactions for insert with check (auth.uid() = user_id);
create policy "active riddles are public" on public.riddles for select using (active_date = current_date);
create policy "users read own riddle solves" on public.riddle_solves for select using (auth.uid() = user_id);
create policy "users save own riddle solves" on public.riddle_solves for insert with check (auth.uid() = user_id);

create index if not exists wall_posts_created_idx on public.wall_posts(created_at desc) where status='published';
create index if not exists wall_posts_parent_idx on public.wall_posts(parent_id);
create index if not exists discoveries_user_idx on public.discoveries(user_id, discovered_at desc);

insert into public.locations (id,title,subtitle,description,fragment,lore,sort_order) values
('library','The Drowned Library','Stories sleep beneath the surface.','A library beneath still black water. Its books remember things that nobody wrote down.','A book floats open by itself. The first line reads: “You were here before.”','The ink is saltwater. A name has been carefully erased from the final page.',1),
('train','The Last Train','A platform outside ordinary time.','The station clock has no hands. A train waits with every window lit, though nobody is aboard.','A ticket lies on the bench. Its destination is printed as: THE PLACE YOU LEFT.','On the reverse, in handwriting you almost recognise: “Do not miss it twice.”',2),
('forest','The Glass Forest','Listen closely. The trees are speaking.','The trees are transparent, and tiny lights move inside their trunks like slow constellations.','One branch rings like a glass bell. A voice whispers: “The path remembers your footsteps.”','A new path appears only when you stop looking directly at it.',3),
('room','Room 404','Something is waiting behind the wall.','A hotel corridor ends at a door that should not exist. The number plate is warm.','Behind the door is a room identical to this one, except for a letter on the desk.','The letter begins: “If you are reading this, the room has found you again.”',4),
('archive','The Moon Archive','Small memories from unknown lives.','Shelves curve around a silver moon. Every jar holds a memory that someone chose not to keep.','A jar glows when you approach. Inside: the sound of someone laughing in another lifetime.','The label says: “Belongs to the one who has not arrived yet.”',5),
('tower','The Signal Tower','A message is trying to get through.','At the edge of a dark sea, a signal tower blinks into the fog. Its receiver is already warm.','A voice breaks through the static: “If anyone can hear this, leave the light on.”','The signal repeats your arrival date, then falls silent.',6)
on conflict (id) do update set title=excluded.title, subtitle=excluded.subtitle, description=excluded.description, fragment=excluded.fragment, lore=excluded.lore, sort_order=excluded.sort_order;
