# Exilium Architecture

## Principles

1. **Server isolation:** every imported record is scoped to `classic` or `blitz`.
2. **Immutable history:** imports create snapshots. New imports do not silently replace old ones.
3. **Provenance:** retain import time, source type, source filename or identifier, parser version, and validation results.
4. **Unknown is not zero:** absent, blank, malformed, and explicit zero values remain distinguishable.
5. **Read-only game integration:** the bot reports and analyzes data; it does not perform game actions.
6. **Replaceable ingestion:** CSV and a future authorized ERIS API adapter feed the same domain model.
7. **Testable calculations:** game formulas live in domain/services modules, not Discord command handlers.

## High-level flow

```text
CSV upload / future authorized ERIS API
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
        +--------+--------+
        |                 |
   Discord commands   Future web UI
```

## Proposed module boundaries

- `src/importers/eris-csv/`: CSV decoding, header mapping, row parsing, validation, and import preview.
- `src/importers/eris-api/`: future adapter only after official API authorization and documentation.
- `src/domain/`: server, kingdom, province, snapshot, and typed value definitions.
- `src/services/`: import orchestration, comparisons, rankings, and derived calculations.
- `src/discord/`: command registration, authorization, linking, and presentation. No domain calculations.
- `tests/`: parser fixtures, domain tests, service tests, and command authorization tests.

## Import lifecycle

1. Identify the server explicitly (Classic or Blitz); never infer it solely from a province name.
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

## Decisions intentionally open

The initial language/runtime, database provider, hosting provider, and Discord library are not locked in by this document. Choose them before implementation based on maintainability, cost, and operational needs. Do not copy Spartan's infrastructure or schema without a separate design decision.
