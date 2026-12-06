-- Exilium 0002: history integrity (applied to Neon project "exilium" on 2026-12-06).
-- Closes two gaps found in review of 0001:
--   1. A snapshot could pair an import from one kingdom/server with a province from another.
--   2. Cascading or direct deletes could remove historical snapshots.

-- 1. Same-kingdom guarantees. Server isolation already follows from
--    imports -> kingdoms -> ages, so tying snapshots to one kingdom ties them to one server.
alter table provinces add constraint provinces_id_kingdom unique (id, kingdom_id);
alter table imports add constraint imports_id_kingdom unique (id, kingdom_id);
alter table import_rows add constraint import_rows_id_import unique (id, import_id);

alter table province_snapshots add column kingdom_id uuid not null;
alter table province_snapshots add constraint province_snapshots_import_kingdom_fk
  foreign key (import_id, kingdom_id) references imports (id, kingdom_id);
alter table province_snapshots add constraint province_snapshots_province_kingdom_fk
  foreign key (province_id, kingdom_id) references provinces (id, kingdom_id);
-- A snapshot's raw row must come from the same import (null import_row_id is allowed).
alter table province_snapshots add constraint province_snapshots_row_import_fk
  foreign key (import_row_id, import_id) references import_rows (id, import_id);

-- Re-create the view so it includes the new column.
create or replace view province_current with (security_invoker = true) as
  select distinct on (s.province_id) s.*
  from province_snapshots s
  join imports i on i.id = s.import_id
  where i.status = 'confirmed'
  order by s.province_id, i.captured_at desc, s.id desc;

-- 2. History cannot be deleted by accident, including via ON DELETE CASCADE from imports.
--    A deliberate admin purge must first run, in the same transaction:
--      select set_config('exilium.allow_history_delete', 'on', true);
create function forbid_history_delete() returns trigger language plpgsql set search_path = '' as $fn$
begin
  if coalesce(current_setting('exilium.allow_history_delete', true), '') <> 'on' then
    raise exception '% rows are history and cannot be deleted; a deliberate admin purge must first set exilium.allow_history_delete = on', tg_table_name;
  end if;
  if tg_level = 'ROW' then
    return old;
  end if;
  return null;
end
$fn$;

create trigger province_snapshots_no_delete before delete on province_snapshots
  for each row execute function forbid_history_delete();
create trigger import_rows_no_delete before delete on import_rows
  for each row execute function forbid_history_delete();
create trigger snapshot_spells_no_delete before delete on snapshot_spells
  for each row execute function forbid_history_delete();
create trigger province_snapshots_no_truncate before truncate on province_snapshots
  for each statement execute function forbid_history_delete();
create trigger import_rows_no_truncate before truncate on import_rows
  for each statement execute function forbid_history_delete();
create trigger snapshot_spells_no_truncate before truncate on snapshot_spells
  for each statement execute function forbid_history_delete();
