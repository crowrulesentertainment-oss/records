-- CrowRules Records 2027: additive catalog foundation.
-- Apply only after reviewing against the existing CrowRules Supabase project.
-- This migration creates an isolated schema and does not modify existing public tables.
create schema if not exists records;

create table if not exists records.genres (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  parent_id uuid references records.genres(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists records.artists (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid references auth.users(id) on delete set null,
  display_name text not null,
  slug text not null unique,
  artist_type text not null default 'solo' check (artist_type in ('solo','band','group','producer','songwriter','collective','other')),
  biography text,
  location text,
  status text not null default 'pending' check (status in ('pending','active','inactive','archived')),
  relationship_type text check (relationship_type in ('signed','affiliate','collaborator')),
  is_featured boolean not null default false,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists records.artist_genres (
  artist_id uuid not null references records.artists(id) on delete cascade,
  genre_id uuid not null references records.genres(id) on delete cascade,
  primary key (artist_id, genre_id)
);

create table if not exists records.submissions (
  id uuid primary key default gen_random_uuid(),
  artist_name text not null,
  contact_email text not null,
  artist_type text not null default 'solo',
  primary_genre text not null,
  location text,
  interest text,
  music_link text not null,
  biography text not null,
  social_links text,
  status text not null default 'received' check (status in ('received','screening','under_review','shortlisted','invited','agreement_pending','approved','declined','withdrawn','on_hold')),
  applicant_user_id uuid references auth.users(id) on delete set null,
  consent_acknowledged_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists records.releases (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text not null unique,
  release_type text not null check (release_type in ('single','ep','album','compilation','soundtrack','live','remix','deluxe')),
  release_date date,
  artwork_path text,
  status text not null default 'draft' check (status in ('draft','in_review','approved','scheduled','published','archived')),
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists records.release_artists (
  release_id uuid not null references records.releases(id) on delete cascade,
  artist_id uuid not null references records.artists(id) on delete restrict,
  credit_role text not null default 'primary',
  display_order integer not null default 0,
  primary key (release_id, artist_id, credit_role)
);

create table if not exists records.tracks (
  id uuid primary key default gen_random_uuid(),
  release_id uuid not null references records.releases(id) on delete cascade,
  title text not null,
  track_number integer not null default 1,
  duration_seconds integer check (duration_seconds is null or duration_seconds >= 0),
  isrc text,
  explicit boolean not null default false,
  status text not null default 'draft' check (status in ('draft','approved','published','restricted','archived')),
  created_at timestamptz not null default now(),
  unique (release_id, track_number)
);

create table if not exists records.track_assets (
  id uuid primary key default gen_random_uuid(),
  track_id uuid not null references records.tracks(id) on delete cascade,
  asset_kind text not null check (asset_kind in ('master','streaming','preview','instrumental','acapella')),
  storage_path text not null,
  mime_type text,
  bitrate_kbps integer,
  sample_rate_hz integer,
  is_public_playback boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists records.playlists (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid references auth.users(id) on delete cascade,
  title text not null,
  description text,
  visibility text not null default 'private' check (visibility in ('private','unlisted','public')),
  created_at timestamptz not null default now()
);

create table if not exists records.playlist_tracks (
  playlist_id uuid not null references records.playlists(id) on delete cascade,
  track_id uuid not null references records.tracks(id) on delete cascade,
  position integer not null,
  added_at timestamptz not null default now(),
  primary key (playlist_id, track_id),
  unique (playlist_id, position)
);

create table if not exists records.artist_follows (
  user_id uuid not null references auth.users(id) on delete cascade,
  artist_id uuid not null references records.artists(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, artist_id)
);

-- RLS is enabled immediately. No browser-facing write policies are created here.
-- Privileged writes are added alongside reviewed Edge Functions and role policies.
do $$
declare t text;
begin
  foreach t in array array['genres','artists','artist_genres','submissions','releases','release_artists','tracks','track_assets','playlists','playlist_tracks','artist_follows']
  loop
    execute format('alter table records.%I enable row level security', t);
  end loop;
end $$;

-- Published catalog read policies only. Staff publication remains a trusted backend task.
create policy "public read published artists" on records.artists
for select to anon, authenticated
using (status = 'active' and published_at is not null);

create policy "public read genres" on records.genres
for select to anon, authenticated using (true);

create policy "public read published releases" on records.releases
for select to anon, authenticated
using (status = 'published' and published_at is not null);

create policy "public read published tracks" on records.tracks
for select to anon, authenticated
using (status = 'published' and exists (
  select 1 from records.releases r
  where r.id = release_id and r.status = 'published' and r.published_at is not null
));

-- Playlist owner policies; public playlists can be read by anyone.
create policy "read public or owned playlists" on records.playlists
for select to anon, authenticated
using (visibility = 'public' or owner_user_id = auth.uid());

create policy "owners manage own playlists" on records.playlists
for all to authenticated
using (owner_user_id = auth.uid())
with check (owner_user_id = auth.uid());

create policy "read tracks in visible playlists" on records.playlist_tracks
for select to anon, authenticated
using (exists (
  select 1 from records.playlists p
  where p.id = playlist_id and (p.visibility = 'public' or p.owner_user_id = auth.uid())
));

create policy "playlist owners manage playlist tracks" on records.playlist_tracks
for all to authenticated
using (exists (select 1 from records.playlists p where p.id = playlist_id and p.owner_user_id = auth.uid()))
with check (exists (select 1 from records.playlists p where p.id = playlist_id and p.owner_user_id = auth.uid()));

create policy "users manage own artist follows" on records.artist_follows
for all to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

-- Deliberately no public policies for submissions or track_assets.
-- Configure schema usage/table grants and Supabase API exposure only after RLS tests.
