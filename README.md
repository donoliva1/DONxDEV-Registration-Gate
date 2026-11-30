# DONxDEV FiveM Web Registration Gate

A starter project containing a website account portal, player identifier linking, optional approval status, Discord OAuth linking and a FiveM connection gate.

## Features
- Registration/login (bcrypt password hashing)
- Account status: approved, pending, rejected, banned
- FiveM identifier linking via a short-lived six-character code generated at connection time
- FiveM connection deferrals: reject unlinked / unapproved accounts and show linking instructions
- Discord OAuth2 identity linking (identify scope)
- Admin player-status controls and activity logs (admin Discord IDs configured in environment)
- MySQL persistence, rate limiting, Helmet security headers

## Requirements
- Node.js 20+
- MySQL 8+ / MariaDB compatible server
- FiveM server
- HTTPS recommended for public production hosting

## Install the web service
1. Install Node.js 20 or newer and MySQL.
2. Create a database and import `server/schema.sql` (it creates the database `donxdev_gate`).
3. In this project folder run `npm install`.
4. Copy `.env.example` to `.env` and fill in MySQL settings, a strong `SESSION_SECRET`, `BASE_URL`, `FIVEM_API_KEY`, and admin Discord IDs.
5. Set `REQUIRE_ADMIN_APPROVAL=true` if every account should await admin approval; otherwise new accounts default to approved.
6. Run `npm start` and test locally at `http://localhost:3000`.
7. For public deployment, put the app behind a TLS-enabled reverse proxy (HTTPS), use a production session store instead of Express MemoryStore, restrict API network access, and set `NODE_ENV=production`.

## Discord OAuth setup
1. Create an application in Discord Developer Portal and configure OAuth2.
2. Add redirect URI exactly matching `DISCORD_REDIRECT_URI`, e.g. `https://your-domain/auth/discord/callback`.
3. Add `DISCORD_CLIENT_ID` and `DISCORD_CLIENT_SECRET` to `.env`.
4. Players log into the web portal first, then use **Link Discord account**.
5. Admin IDs are checked against `ADMIN_DISCORD_IDS` after Discord linking. Log out/in if admin access does not appear.

## Install FiveM resource
1. Copy the `fivem` folder into your resources and rename it `donxdev_registration_gate`.
2. In `fivem/server.lua`, set `Config.ApiUrl` to the reachable API address and `Config.ApiKey` to the same key as `FIVEM_API_KEY` in `.env`.
3. Add `ensure donxdev_registration_gate` to `server.cfg`.
4. Ensure the web API is reachable from the FiveM server. If both run on the same host, `127.0.0.1` may work. If not, use the private network address, firewall it, and use HTTPS where practical.
5. Players connect once, receive a link code if not linked, register/login, submit the code in their dashboard, then reconnect.

## Environment variables
See `.env.example`. Also add:

```env
FIVEM_API_KEY=long_random_secret_shared_with_fivem_resource
REQUIRE_ADMIN_APPROVAL=false
```

Generate a key with a secure random generator. Do not commit `.env` or share API secrets.

## Important limitations / production hardening
- This is a starter package, not a fully audited production service.
- FiveM identifiers are checked using the first available `license:` (or `license2:`), then Discord, then another identifier. Linking binds the identifier chosen by the gate to the logged-in web account.
- API key authentication is used between FiveM and the backend. Do not expose the key publicly or allow public access to the gate API.
- Express's default in-memory session store is for development only; replace it with a persistent store before production.
- Admin controls are enabled for Discord IDs in `ADMIN_DISCORD_IDS` after a user links their Discord account.
- Add email verification, CAPTCHA, password reset, CSRF protections, monitoring, backups and security review before running a large public server.
- Registration is approved by default unless `REQUIRE_ADMIN_APPROVAL=true` is set. Admin approval and the account status are checked on every connection.
