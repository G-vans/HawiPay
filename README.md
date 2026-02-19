# HawiPay

Autonomous FX monitoring and execution agent that keeps an eye on M-Pesa, Wise, and USDC/crypto rails for Kenyan freelancers, then pings them (and can execute) when a favorable conversion window opens.

## Stack (initial scaffold)
- Ruby 3.4.3 (rbenv) / Rails 8.1.1 (API mode)
- PostgreSQL (primary DB)
- Solid Queue / Solid Cache / Solid Cable pre-wired from the new app template
- Kamal (deployment skeleton generated automatically)

## Local setup
```bash
# ensure rbenv shims are first on PATH
export PATH="$HOME/.rbenv/shims:$PATH"

cd /Users/macbook/Documents/Hackathons/HawiPay
bundle install
bin/rails db:setup
bin/dev   # or bin/rails server
```

## API surface (so far)
| Endpoint | Method | Purpose |
| --- | --- | --- |
| `/api/v1/rates` | GET | Returns latest normalized rate snapshots per provider for GBP→KES. Falls back to stub fetchers if cache empty. |
| `/api/v1/opportunities` | GET | Runs Decision::OpportunityBuilder over recent snapshots to highlight the current best route + savings. |
| `/api/v1/subscriptions` | POST | Upserts an alert subscription (channel + target) tied to a corridor and optional savings/auto-execute prefs. |

## Domain objects & services
- `Corridor`, `RateSnapshot`, `AlertSubscription` models + migrations with sensible indexes/defaults
- `RateFetchers::BaseFetcher` + Wise/M-Pesa/Crypto implementations (real HTTP calls when credentials are present, otherwise logged stubs)
- `Decision::OpportunityBuilder` to score routes and emit presentation-friendly data
- Presenters keep the API payloads tidy for the eventual OpenClaw skill + messaging layer

## Environment & secrets
Set the following to enable live data:

| Variable | Purpose |
| --- | --- |
| `WISE_API_KEY` | Bearer token for the Wise Rates API |
| `WISE_FEE_FLAT_CENTS` / `WISE_FEE_PERCENT` | Optional overrides for Wise fee assumptions |
| `MPESA_RATES_URL` | Endpoint that returns latest M-Pesa conversion info (JSON) |
| `MPESA_RATES_TOKEN` | Optional auth token/header for the M-Pesa endpoint |

Without these, the fetchers fall back to deterministic stub data and log a warning, so local dev/tests keep working.

## Background polling
Solid Queue + `config/recurring.yml` now trigger `RatePollingJob` every 2 minutes in development (5 minutes in production). To run the queue/recurring worker locally:
```bash
bin/jobs start
```
This spawns the Solid jobs runner + recurring scheduler so rates keep streaming into `rate_snapshots` even when the API isn’t hit.

## Tests
```bash
bin/rails test
```
Covers the `/rates` and `/opportunities` endpoints to ensure they return the expected JSON structure.

## Reference notes
- Strategy checklist: `~/.openclaw/workspace/notes/hawipay-plan.md`
- Architecture doc: `~/.openclaw/workspace/notes/hawipay-architecture.md`

Next up: wire the rate ingestion + opportunity endpoints, then connect the OpenClaw agent + messaging layer.
