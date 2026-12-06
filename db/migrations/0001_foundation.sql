-- Exilium foundation schema (applied to Neon project "exilium" on 2026-12-06).
-- Classic and Blitz are isolated: every server-scoped table carries `server`,
-- and composite foreign keys stop a Blitz import from attaching to a Classic kingdom.
-- Login users live in neon_auth."user" (managed by Neon Auth).
-- Column names on province_snapshots follow the export headers (lowercased, spaces -> _)
-- on purpose: no meaning is assumed for fields whose formulas are not yet documented.
-- Unknown is not zero: every metric column is nullable.

create table ages (
  id uuid primary key default gen_random_uuid(),
  server text not null check (server in ('classic','blitz')),
  label text not null,
  started_at timestamptz,
  ended_at timestamptz,
  is_current boolean not null default false,
  created_at timestamptz not null default now(),
  unique (server, label),
  constraint ages_id_server unique (id, server)
);
create unique index ages_one_current_per_server on ages (server) where is_current;

create table kingdoms (
  id uuid primary key default gen_random_uuid(),
  server text not null check (server in ('classic','blitz')),
  age_id uuid not null,
  kd_code text not null check (kd_code ~ '^[0-9]{1,3}:[0-9]{1,3}$'),
  name text,
  is_home boolean not null default false,
  created_at timestamptz not null default now(),
  unique (age_id, kd_code),
  constraint kingdoms_id_server unique (id, server),
  foreign key (age_id, server) references ages (id, server)
);

create table provinces (
  id uuid primary key default gen_random_uuid(),
  kingdom_id uuid not null references kingdoms(id) on delete restrict,
  slot int not null check (slot > 0),
  name text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (kingdom_id, slot)
);

create table accounts (
  user_id uuid primary key references neon_auth."user"(id) on delete cascade,
  display_name text,
  discord_id text unique,
  province_id uuid references provinces(id) on delete set null,
  role text not null default 'member' check (role in ('owner','leader','member')),
  created_at timestamptz not null default now()
);

create table imports (
  id uuid primary key default gen_random_uuid(),
  server text not null check (server in ('classic','blitz')),
  kingdom_id uuid not null,
  source_type text not null check (source_type in ('eris_csv','manual')),
  original_filename text,
  content_sha256 text not null check (content_sha256 ~ '^[0-9a-f]{64}$'),
  parser_version text not null,
  status text not null default 'confirmed' check (status in ('confirmed','failed')),
  allow_duplicate boolean not null default false,
  headers jsonb not null,
  row_count int not null check (row_count >= 0),
  warnings jsonb not null default '[]'::jsonb,
  captured_at timestamptz not null default now(),
  imported_by uuid references neon_auth."user"(id) on delete set null,
  created_at timestamptz not null default now(),
  constraint imports_id_server unique (id, server),
  foreign key (kingdom_id, server) references kingdoms (id, server)
);
-- Re-uploading the same file is rejected unless the user deliberately sets allow_duplicate.
create unique index imports_idempotent on imports (kingdom_id, content_sha256)
  where status = 'confirmed' and not allow_duplicate;

-- Original row as [header, value] pairs in file order (headers can repeat, e.g. race / Race).
create table import_rows (
  id bigint generated always as identity primary key,
  import_id uuid not null references imports(id) on delete cascade,
  row_number int not null check (row_number >= 1),
  raw_cells jsonb not null,
  parse_status text not null check (parse_status in ('ok','warning','error')),
  warnings jsonb not null default '[]'::jsonb,
  unique (import_id, row_number)
);

create table province_snapshots (
  id bigint generated always as identity primary key,
  import_id uuid not null references imports(id) on delete cascade,
  province_id uuid not null references provinces(id) on delete restrict,
  import_row_id bigint references import_rows(id) on delete cascade,
  source_slot int,
  province_name text not null,
  ruler text,
  race_display text,      -- export column "race" (display name)
  race_code text,         -- export column "Race" (internal code)
  personality_code text,
  honor bigint, acres bigint, nw bigint, nwpa numeric,
  off bigint, def bigint, off_hm bigint, def_hm bigint, raw_off bigint, raw_def bigint,
  off_mod numeric, def_mod numeric, opa numeric, dpa numeric,
  sold bigint, os bigint, ds bigint, elites bigint, horses bigint, pris bigint,
  units bigint, armies bigint,
  os_tr bigint, ds_tr bigint, elite_tr bigint, thief_tr bigint,
  draft text, draft_tgt numeric, wage numeric,
  thieves bigint, rtpa numeric, otpa numeric, dtpa numeric, tpa_mod numeric, stealth numeric,
  wizards bigint, rwpa numeric, owpa numeric, dwpa numeric, wpa_mod numeric,
  mana numeric, wiz_eff numeric,
  peons bigint, ppa numeric, pop_pct numeric, non_peon numeric,
  gold bigint, gcpa numeric, food bigint, runes bigint, be numeric, tb bigint,
  b_cred bigint, s_cred bigint, books bigint,
  map_status text, age_raw text,
  unique (import_id, province_id)
);
create index province_snapshots_province_idx on province_snapshots (province_id, id desc);

create table snapshot_spells (
  snapshot_id bigint not null references province_snapshots(id) on delete cascade,
  list_kind text not null check (list_kind in ('good','bad','draft')),
  spell_code text not null check (spell_code ~ '^[A-Z0-9_]+$'),
  primary key (snapshot_id, list_kind, spell_code)
);
create index snapshot_spells_code_idx on snapshot_spells (spell_code);

-- Catalogs learned from imports. Details stay 'unknown' until confirmed in game or from the rules.
create table spell_catalog (
  server text not null check (server in ('classic','blitz')),
  spell_code text not null check (spell_code ~ '^[A-Z0-9_]+$'),
  display_name text,
  details_status text not null default 'unknown' check (details_status in ('unknown','confirmed')),
  spell_type text, effect text, cost text, duration text, notes text,
  first_seen_at timestamptz not null default now(),
  first_seen_import_id uuid references imports(id) on delete set null,
  primary key (server, spell_code)
);

create table race_codes (
  server text not null check (server in ('classic','blitz')),
  code text not null,
  display_name text,
  status text not null default 'unconfirmed' check (status in ('unconfirmed','confirmed')),
  source_note text,
  primary key (server, code)
);

create table personality_codes (
  server text not null check (server in ('classic','blitz')),
  code text not null,
  display_name text,
  status text not null default 'unconfirmed' check (status in ('unconfirmed','confirmed')),
  source_note text,
  primary key (server, code)
);

-- Latest confirmed snapshot per province.
create view province_current with (security_invoker = true) as
  select distinct on (s.province_id) s.*
  from province_snapshots s
  join imports i on i.id = s.import_id
  where i.status = 'confirmed'
  order by s.province_id, i.captured_at desc, s.id desc;

-- Immutable history: snapshots, raw rows and spell lists are never updated in place.
create function forbid_update() returns trigger language plpgsql set search_path = '' as $fn$
begin
  raise exception '% rows are immutable; add a new import instead', tg_table_name;
end
$fn$;
create trigger province_snapshots_immutable before update on province_snapshots
  for each row execute function forbid_update();
create trigger import_rows_immutable before update on import_rows
  for each row execute function forbid_update();
create trigger snapshot_spells_immutable before update on snapshot_spells
  for each row execute function forbid_update();

-- Our own error log (Vercel Hobby keeps runtime logs only 1 hour).
create table if not exists error_log (
  id bigint generated always as identity primary key,
  at timestamptz not null default now(),
  source text not null,
  message text not null,
  detail jsonb
);

-- Seed: Classic codes seen in the Classic export (kingdom 3:2, 2026-12-03).
insert into spell_catalog (server, spell_code, notes)
select 'classic', c,
  'Seen in the Classic kingdom export (kingdom 3:2, 2026-12-03). Details not yet confirmed from the rules or in game.'
from unnest(array['ANIMATE_DEAD','BUILDERS_BOON','EXPLOSIONS','FERTILE_LANDS','FOUNTAIN_OF_KNOWLEDGE',
  'GREED','INSPIRE_ARMY','LOVE_AND_PEACE','MAGIC_SHIELD','MINOR_PROTECTION','MIST','NATURES_BLESSING',
  'PALADINS_INSPIRATION','PATRIOTISM','PITFALLS','QUICK_FEET','REFLECT_MAGIC','REVELATION',
  'RIGHTEOUS_AGGRESSOR','STORMS','WRATH']) as c;

insert into race_codes (server, code, display_name, status, source_note) values
  ('classic','AVIAN','Avian','confirmed','Matched against the export display-name column'),
  ('classic','DRACONIAN','Dragonkin','confirmed','Matched against the export display-name column'),
  ('classic','FAERY','Faerie','confirmed','Matched against the export display-name column'),
  ('classic','HUMAN','Human','confirmed','Matched against the export display-name column'),
  ('classic','UNDEAD','Undead','confirmed','Matched against the export display-name column');

insert into personality_codes (server, code, display_name, status, source_note) values
  ('classic','FREAK','Berserker','confirmed','Export says FREAK, Throne page says Berserker'),
  ('classic','MERCHANT',null,'unconfirmed','Seen in the Classic export; in-game name not yet confirmed'),
  ('classic','MYSTIC',null,'unconfirmed','Seen in the Classic export; in-game name not yet confirmed'),
  ('classic','SAGE',null,'unconfirmed','Seen in the Classic export; in-game name not yet confirmed'),
  ('classic','TACTICIAN',null,'unconfirmed','Seen in the Classic export; in-game name not yet confirmed'),
  ('classic','WARLORD',null,'unconfirmed','Seen in the Classic export; in-game name not yet confirmed');

-- Deny-by-default if a Data API is ever enabled. The app connects as the table owner
-- through the server-side DATABASE_URL, which bypasses RLS.
alter table ages enable row level security;
alter table kingdoms enable row level security;
alter table provinces enable row level security;
alter table accounts enable row level security;
alter table imports enable row level security;
alter table import_rows enable row level security;
alter table province_snapshots enable row level security;
alter table snapshot_spells enable row level security;
alter table spell_catalog enable row level security;
alter table race_codes enable row level security;
alter table personality_codes enable row level security;
alter table error_log enable row level security;
