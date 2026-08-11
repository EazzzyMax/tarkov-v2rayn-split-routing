# Instructions for AI agents

This repository publishes sanitized v2rayN routing rules. Read `AI_AGENT.md` before diagnosing or installing anything.

- Never commit or print VPN share links, UUIDs, Reality keys, server addresses, complete `guiNDB.db`, `guiNConfig.json`, or generated full Xray configs.
- Inspect local state read-only first. Back up configuration before any write.
- Preserve rule order: Tarkov/BSG direct must precede all proxy and geo rules; the final rule must be direct.
- Never add an unscoped UDP port-range proxy rule for Discord.
- Do not modify, inject into, or automate the game or anti-cheat process.
- Prefer the Standard route unless compatible RunetFreedom geo categories are proven present.
- Run `scripts/Test-RouteFiles.ps1` after every route change.
