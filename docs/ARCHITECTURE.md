# Exilium Architecture

## Principles

1. **Server isolation:** every imported record is scoped to its game server. Classic is the initial target; Blitz is a future target.
2. **Immutable history:** imports create snapshots. New imports do not silently replace old ones.
3. **Provenance:** retain import time, source type, source filename or identifier, parser version, and validation results.
4. **Unknown is not zero:** absent, blank, malformed, and explicit zero values remain distinguishable.
5. **Project independence:** Exilium owns its infrastructure, credentials, data, and deployment configuration; it does not share Spartan resources.
6. **Replaceable ingestion:** CSV and a future authorized ERIS API adapter feed the same domain model.
7. **Testable calculations:** game formulas live in domain/services modules, independent of any future interface or bot.

## Confirmed infrastructure

- **Hosting/deployment:** Vercel.
- **Database:** Neon PostgreSQL.
- Exilium uses its own Vercel project and Neon project/database, with separate credentials and environment configuration.
- The initial application scaffold uses Next.js (TypeScript, App Router) and Neon's serverless driver.
- No importer is implemented by this scaffold.
- No Discord bot has been built or implemented. A Discord bot is future work only; its scope and technical design remain undecided.

## Database schema and migration ownership

- The foundation schema is recorded in `db/migrations/0001_foundation.sql`. It was applied to the Exilium Neon project `exilium` on 2026-12-06. **Do not execute it again.**
- The history-integrity changes are recorded in `db/migrations/0002_history_integrity.sql`. Migration 0002 was applied and tested in the same Neon project on 2026-12-06. **Do not execute it again.**
- Migration 0002 closes the two review gaps identified in migration 0001: it enforces same-kingdom relationships between snapshots, imports, provinces, and raw import rows; and it blocks accidental deletion or truncation of historical snapshot, raw-row, and spell data, including deletes caused by cascading foreign keys.
- A deliberate history purge requires explicitly setting `exilium.allow_history_delete` to `on` within the same transaction. This is an exceptional administrative operation, not routine application behavior.
- Schema changes are managed by Claude through the Neon connector. A future migration must be separately authored, reviewed, and applied through that workflow before its status is represented as applied in the repository.
- Do not run schema push, migration, seed, reset, or destructive database operations as part of routine app scaffolding.

## Current application scope

- Classic is the initial game-server target.
- Blitz is a future target and is not currently implemented.
- There is no importer yet.
- There is no Discord bot yet.
- The current work is the website/application foundation and its connection to Exilium's own Neon database.

## Planned high-level data flow

```text
Classic CSV upload (initial target) / future authorized ERIS API
                         |
                         v
                Future import adapter
                         |
                         v
               Validation and preview
                         |
                    user confirms
                         |
                         v
              Snapshot + normalized data
                         |
                   domain services
                         |
                   Future web UI
```

This is a conceptual future flow, not a description of currently implemented importer or bot functionality.

## Proposed module boundaries

These are possible future boundaries, not existing implemented modules:

- `src/importers/eris-csv/`: Classic CSV decoding, header mapping, row parsing, validation, and import preview.
- `src/importers/eris-api/`: future adapter only after official API authorization and documentation.
- `src/domain/`: server, kingdom, province, snapshot, and typed value definitions.
- `src/services/`: import orchestration, comparisons, rankings, and derived calculations.
- `tests/`: parser fixtures, domain tests, and service tests.

A Discord bot may be considered as a separate future feature. It has not been built; no commands, authorization flow, hosting model, or execution architecture are established.

## Future import lifecycle

1. Identify the server explicitly. The first implementation should accept Classic; Blitz must not be accepted as implemented until its importer and validation are built.
2. Parse the file without writing records.
3. Validate required headers, row shape, numeric fields, duplicate province rows, and age/period consistency.
4. Return a preview with row counts and warnings.
5. On explicit confirmation, store the import record and snapshot rows transactionally.
6. Keep the original file or a secure source reference according to the eventual storage policy; never publish private exports.
7. Make retries idempotent using a stable import fingerprint while allowing a deliberate re-import when the user requests it.

## Identity and history

Names may change and may not be globally unique. Use stable source identifiers when ERIS supplies them. Until then, use a documented composite identity scoped by server and kingdom/province context, and preserve the original names on every snapshot.

Historical comparisons must compare compatible server and game-period data. Missing values must remain null/unknown rather than being coerced to zero.

## Data and deployment configuration

- Store the Neon connection string as a secret environment variable named `DATABASE_URL` in local development and the appropriate Vercel environment settings.
- Empty Discord application placeholders may remain in `.env.example` for possible future use. No Discord credentials are currently required or configured for an implemented bot.
- Never commit populated environment files or credentials.
- Use separate development/preview/production configuration deliberately; do not point previews at production data by default.
- Define backup, restore, and retention practices before production data is introduced.

## Implementation decisions still open

The storage policy for original CSV files, detailed importer behavior, and whether/when to build a Discord bot remain open. The Discord bot's architecture and hosting model should be decided only when that feature is actually scoped. Do not infer unsupported Classic/Blitz aliases or game formulas.
