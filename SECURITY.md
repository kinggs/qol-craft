# Security Policy

## Reporting a vulnerability

Report security issues privately using GitHub's **Security** tab → **Report a vulnerability**. Do not open a public issue.

## What counts as a security issue here

This repository primarily holds documentation, design specs, and agent skills, plus small helper scripts under `scripts/`. Relevant security reports include:

- Unsafe command execution, path traversal, or archive extraction flaws in helper scripts (`scripts/`).
- Accidental leaks of credentials, private keys, or personal data in commits or scripts.
- Prompt-injection or unsafe command recommendations inside `.agents/skills/`.

Architectural disagreements, game-specific mod bugs, or missing multiplayer edge cases are normal issues — please open a public issue or PR for those.

## What to expect

- One person maintains this project in spare time; replies may be slow.
- There is no bug bounty.
- Fixes are credited to the reporter if desired.
- Only the latest `main` branch is supported.
