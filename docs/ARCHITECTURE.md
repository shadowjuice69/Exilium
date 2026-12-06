# Exilium Architecture

## Principles

1. **Server isolation:** every imported record is scoped to its game server. Classic is the initial target; Blitz is a future target.
2. **Immutable history:** imports create snapshots. New imports do not silently replace old ones.
3. **Provenance:** retain import time, source type, source filename or identifier, parser version, and validation results.
4. **Unknown is not zero:** absent, blank, malformed, and explicit zero values remain distinguishable.
5. **Read-only game integration:** the bot reports and analyzes data; it does not perform game actions.
6. **Replaceable ingestion:** CSV and a future authorized ERIS API adapter feed the same domain model.
7. **Testable calculations:** game formulas live in domain/services modules, not Discord command handlers.
8. **Project independence:** Exilium owns its infrastructure, credentials, data, and deployment configuration; it does not share Spartan resources.

## Confirmed infrastructure

- **Hosting/deployment:** Vercel.
- **Database:** Neon PostgreSQL.
- Exilium uses its own Vercel project and Neon project/database, with separate credentials and environment configuration.
- The initial application scaffold uses Next.js (TypeScript, App Router) and Neon's serverless driver.
- No importer is implemented by this scaffold.

## Database schema and migration ownership

- The applied foundation schema is checked into `db/migrations/0001_foundation.sql` as a record of the SQL already applied to the Exilium Neon database.
- **Do not execute this migration again.** It was applied and tested in the Neon project `exilium` on 2026-12-06.
- Schema changes are managed by Claude through the Neon connector. A future migration must be separately authored, reviewed, and applied through that workflow before its status is represented as applied in the repository.
- Do not run schema push, migration, seed, reset, or destructive database operations as part of routine app scaffolding.

## High-level flow

```text
Classic CSV upload (initial target) / future authorized ERIS API
                         |
                         v
                Import adapter + parser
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
              +----------+----------+
              |                     |
        Discord commands       Future web UI
```

## Proposed module boundaries

- `src/importers/eris-csv/`: Classic CSV decoding, header mapping, row parsing, validation, and import preview.
- `src/importers/eris-api/`: future adapter only after official API authorization and documentation.
- `src/domain/`: server, kingdom, province, snapshot, and typed value definitions.
- `src/services/`: import orchestration, comparisons, rankings, and derived calculations.
- `src/discord/`: command registration, authorization, linking, and presentation. No domain calculations.
- `tests/`: parser fixtures, domain tests, service tests, and command authorization tests.

## Import lifecycle

1. Identify the server explicitly. The first implementation accepts Classic; Blitz must not be accepted as implemented until its importer and validation are built.
2. Parse the file without writing records.
3. Validate required headers, row shape, numeric fields, duplicate province rows, and age/period consistency.
4. Return a preview with row counts and warnings.
5. On explicit confirmation, store the import record and snapshot rows transactionally.
6. Keep the original file or a secure source reference according to the eventual storage policy; never publish private exports.
7. Make retries idempotent using a stable import fingerprint while allowing a deliberate re-import when the user requests it.

## Identity and history

Names may change and may not be globally unique. Use stable source identifiers when ERIS supplies them. Until then, use a documented composite identity scoped by server and kingdom/province context, and preserve the original names on every snapshot.

Historical comparisons must compare compatible server and game-period data. Missing values must remain null/unknown rather than being coerced to zero.

## Discord security model

- A kingdom must be linked through an explicit, short-lived, single-use verification flow.
- A kingdom's authorized leader controls bot enablement and sharing.
- Enforce read-only permissions in code, not merely in command descriptions.
- Check authorization on every command and data access.
- Avoid exposing one kingdom's private data to another.
- Keep tokens and link secrets out of logs and public repository files.

The hosting and execution design for the Discord component must be evaluated before implementation; this document does not assume a persistent bot process runs inside Vercel.

## Data and deployment configuration

- Store the Neon connection string as a secret environment variable named `DATABASE_URL` in local development and the appropriate Vercel environment settings.
- Keep Discord application credentials in `DISCORD_APPLICATION_ID`, `DISCORD_PUBLIC_KEY`, and `DISCORD_BOT_TOKEN`; never commit populated values.
- Never commit populated environment files or credentials.
- Use separate development/preview/production configuration deliberately; do not point previews at production data by default.
- Define backup, restore, and retention practices before production data is introduced.

## Implementation decisions still open

The storage policy for original CSV files, detailed importer behavior, and Discord execution model must be selected and documented before implementation. Do not infer unsupported Classic/Blitz aliases or game formulas.
