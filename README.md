# Exilium

**Exiled Reign kingdom management, intelligence, and Discord bot system.**

Exilium is a community-oriented toolkit for organizing kingdom information from authorized Exiled Reign data sources. The project is designed to support **Classic** and **Blitz** as separate game servers, preserve imported snapshots, and provide useful kingdom analysis without taking in-game actions.

> **Project status:** Foundation stage. CSV export ingestion is the first supported data path. ERIS API integration is planned only when official access and documentation are available.

## Goals

- Import and validate ERIS CSV exports.
- Keep Classic and Blitz data isolated.
- Preserve source files and historical snapshots; never silently overwrite prior imports.
- Build normalized province, kingdom, and snapshot records.
- Provide kingdom overviews, province profiles, comparisons, and military/economy analysis.
- Offer a Discord interface for authorized kingdom members.
- Keep ingestion independent from Discord so future official API integration can reuse the domain and services.

## Planned capabilities

1. **CSV import:** upload, parse, validate, preview, and commit supported exports.
2. **Kingdom intelligence:** province profiles, kingdom summaries, rankings, and snapshot comparisons.
3. **Strategy tools:** military readiness, OPA/DPA, TPA/WPA, economy, and building-efficiency calculations where source data supports them.
4. **Discord bot:** read-only reporting and analysis, with kingdom-controlled linking and sharing.
5. **Official ERIS integration:** a future adapter, gated on authorized API access.

## Supported servers

- **Classic** — isolated server namespace.
- **Blitz** — isolated server namespace.

A province or kingdom identity must always be scoped to its server. Never merge records across servers just because names match.

## Data-source and safety boundaries

- CSV exports supplied by an authorized user are the initial source of truth.
- Do not scrape authenticated ERIS pages, bypass sign-in, or reverse-engineer private endpoints.
- Do not assume API access until ERIS provides official authorization and documentation.
- The bot is intended for read-only intelligence. It must not issue attacks, spells, operations, aid, or in-game orders.
- Do not commit credentials, tokens, private exports, or personal data. See [Security](docs/SECURITY.md).

## Repository map

```text
docs/
  ARCHITECTURE.md
  CSV_SCHEMA.md
  SECURITY.md
src/
  importers/eris-csv/
  domain/
  services/
  discord/
tests/
```

The source directories will be introduced as implementation work begins; this initial foundation documents the intended boundaries.

## Development approach

- Work in small, reviewable pull requests.
- Add tests with each parser or calculation feature.
- Preserve raw import provenance and historical snapshots.
- Treat missing values as unknown, not zero.
- Keep game-specific assumptions documented and testable.
- Do not add a license until the project owner chooses one. Public visibility alone does not grant permission to reuse the code.

## Current next steps

1. Agree on the initial runtime, database, and deployment choices.
2. Implement a CSV parser with fixture-based tests.
3. Define the normalized data model and import preview/commit flow.
4. Add read-only Discord commands after the data layer is reliable.

## Contributing

Issues and pull requests are welcome. Please include the affected server (Classic or Blitz), a sanitized sample when reporting import issues, and expected versus actual behavior. Never attach credentials or private kingdom data to public issues.
