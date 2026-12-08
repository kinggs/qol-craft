# Security Policy

## Reporting a vulnerability

Report security issues privately using GitHub's **Security** tab → **Report a vulnerability**. Do not open a public issue.

## What counts as a security issue here

This repository holds documentation, design specs, and agent skills (no compiled binaries or game scripts). Relevant security reports include:

- Accidental leaks of credentials, private keys, or personal data in commits.
- Prompt-injection or unsafe command recommendations inside `.agents/skills/`.

Review a skill and its linked instructions before loading it, because an agent can follow those instructions using the tools and permissions you grant it.

Architectural disagreements, game-specific mod bugs, or missing multiplayer edge cases are normal issues — please open a public issue or PR for those.

## What to expect

- One person maintains this project in spare time; replies may be slow.
- There is no bug bounty.
- Fixes are credited to the reporter if desired.
- Only the latest `main` branch is supported.
