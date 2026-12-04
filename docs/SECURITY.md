# Security and Data Handling

## Public repository rules

This repository is public so people and AI tools can inspect the implementation. Therefore:

- Never commit bot tokens, API keys, passwords, database URLs, signing secrets, or private keys.
- Never commit real kingdom exports, private player data, or production database dumps.
- Use synthetic or carefully sanitized fixtures in tests and documentation.
- Keep `.env` files ignored; only placeholder names belong in `.env.example`.
- Review diffs before every push or pull request for accidental secrets and personal data.

## ERIS access

- Use only exports supplied by an authorized user or an official API with explicit authorization.
- Do not bypass authentication, scrape private pages, or call undocumented endpoints.
- Treat future API credentials as secrets and scope them to the minimum required access.

## Discord bot boundaries

The intended bot is read-only. It may display kingdom news/reports and member/province information that the kingdom has authorized it to read. It must not issue attacks, spells, operations, aid, or orders.

A kingdom's designated leader controls bot approval and sharing. Linking codes should be short-lived, single-use, securely generated, and stored hashed where practical. Re-check permissions for each command and prevent cross-kingdom data access.

## Logging

- Never log tokens, authorization headers, link codes, or full private exports.
- Prefer structured logs with request/import IDs.
- Sanitize user-provided filenames and error messages.
- Restrict access to operational logs and define retention before production use.

## Incident response

If a secret is committed, revoke or rotate it immediately. Removing it in a later commit does not make the exposed secret safe. Then remove it from repository history if appropriate and review access logs.
