# ERIS CSV Import Contract

## Status

This document describes the initial **Classic** import target based on a user-provided Classic export sample. It is a working contract, not a claim that every ERIS export version uses identical headers.

**Blitz is not implemented or currently supported by the importer.** The data model should retain a server field so Blitz can be added later as a separate import path, but a Classic parser must not accept or misclassify Blitz exports.

## Server selection

For the initial importer, the server must be explicitly set to `classic` as import metadata. Do not guess the server from CSV contents. Future Blitz support must be added deliberately with its own verified format and tests; until then, reject Blitz imports rather than treating them as Classic.

## Observed columns

The supplied Classic sample included these headers:

```text
slot,province,race,Ruler,Race,Personality,Honor,Acres,NW,NWpa,Off,Def,Off hm,Def hm,Raw off,Raw def,Off mod,Def mod,Opa,Dpa,Sold,OS,DS,Elites,Horses,Pris,Units,Armies,OS Tr,DS Tr,Elite Tr,Thief Tr,Draft,Draft tgt,Wage,Thieves,rTPA,oTPA,dTPA,TPA mod,Stealth,Wizards,rWPA,oWPA,dWPA,WPA mod,Mana,Wiz eff,Peons,Ppa,Pop%,NonPeon,Gold,GCpa,Food,Runes,BE,TB,B-Cred,S-Cred,Books,Good spells,Bad spells,Draft spells,MAP,Age
```

The sample contained 17 province rows. It is a point-in-time snapshot, not a time series.

## Parsing rules

- Preserve the original header text and raw row values for traceability.
- Normalize header names through an explicit alias map; do not rely on column position.
- Handle duplicate semantic headers (the sample contains both `race` and `Race`) without silently overwriting one.
- Trim surrounding whitespace but do not silently rewrite province or ruler names.
- Parse numeric values with strict, documented rules. Preserve the raw value if parsing fails.
- Blank values, missing columns, invalid numbers, and explicit zero are different states.
- Reject structurally invalid files; return row-level warnings for recoverable field issues.
- Detect duplicate province rows within the same import.
- Keep server and import metadata outside the CSV row itself.

## Initial normalized concepts

The first data model should represent:

- **Import:** id, server, source type, original filename, content fingerprint, imported timestamp, parser version, status, warnings.
- **Snapshot:** id, import id, server, age/period label, capture timestamp.
- **Province snapshot:** snapshot id, source slot, province name, ruler, race, personality, and typed metrics.
- **Raw row:** source row number, original header/value mapping, parse status.

Metric groups include land/net worth, offense/defense, military units and armies, draft/wages, thieves, wizards, population, economy, buildings/efficiency, credits, books, and spell state.

## Fields requiring careful interpretation

Fields such as `Off`, `Def`, `Raw off`, `Off mod`, `Opa`, `OS`, `OS Tr`, `rTPA`, `oTPA`, and `dTPA` must remain distinct until their exact meanings and formulas are documented. Similar caution applies to `WPA`, `Mana`, `Wiz eff`, `BE`, `TB`, and the various credit/book/spell fields.

Do not invent formulas or treat a display value as a raw value.

## Versioning

Store a parser/schema version with every import. When ERIS changes its export format, add a new fixture and explicit mapping update. Keep old imports interpretable through their recorded parser version.
