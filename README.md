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

## Background polling & alerts
Solid Queue + `config/recurring.yml` handle both rate ingestion and alert dispatching:
- `RatePollingJob` every 2 minutes (dev) / 5 minutes (prod)
- `AlertDispatchJob` every 3 minutes (dev) / 5 minutes (prod)

Run the jobs/recurring worker locally:
```bash
bin/jobs start
```
Rates will continue to stream into `rate_snapshots` and matching `AlertSubscription`s will fan out messages via the configured adapters.

## Alert transports (env vars)
| Variable | Purpose |
| --- | --- |
| `WHATSAPP_TRANSPORT` | `wacli`, `api`, or blank (auto). `wacli` uses the local CLI, `api` hits the configured HTTP endpoint, blank auto-selects based on available creds. |
| `WACLI_PATH` | Path to the `wacli` binary (defaults to `wacli`). Make sure `wacli auth` has been run before dispatching. |
| `WHATSAPP_API_URL` / `WHATSAPP_API_TOKEN` / `WHATSAPP_SENDER` | Real WhatsApp Business/Twilio endpoint + auth. Missing values fall back to stub/log unless `WHATSAPP_TRANSPORT=wacli`. |
| `TELEGRAM_BOT_TOKEN` | Telegram bot token. Target chat IDs are stored per subscription. |

`email` channel currently routes to the logger adapter for simple console output.

## Circle x402 sandbox (payment execution)
Endpoints:
- `POST /api/v1/executions` – create a payment execution request (amount, corridor, currencies)
- `GET /api/v1/executions` – inspect the execution log/status
- `POST /api/v1/circle/callback` – mock (or real) webhook target that updates execution status
- `POST /api/v1/alert_replies` – webhooks from WhatsApp/Telegram responding with `EXECUTE`, `SNOOZE`, etc.

Environment variables:
| Variable | Purpose |
| --- | --- |
| `CIRCLE_API_KEY` | If set, real Circle API calls will be attempted. Leave blank for stubbed responses. |
| `CIRCLE_API_BASE` | Override API base (defaults to `https://api.circle.com`, but we simulate sandbox when no key). |
| `CIRCLE_PROFILE_ID` / `CIRCLE_SOURCE_WALLET_ID` | Wallet/profile identifier for the business account source. |
| `CIRCLE_DESTINATION_ADDRESS` / `CIRCLE_DESTINATION_CHAIN` | Default blockchain destination when corridor metadata doesn’t override it. |
| `CIRCLE_WEBHOOK_SECRET` | HMAC secret used to verify incoming webhook signatures. Leave blank to skip verification (dev mode). |
| `CIRCLE_CALLBACK_DELAY_SECONDS` | How long the simulator waits before marking an execution as completed (default 8s). |
| `CIRCLE_MAX_AUTO_AMOUNT_CENTS` | Upper bound for auto-executed transfers. Above this, policy blocks agent-triggered payouts. |
| `CIRCLE_MANUAL_CONFIRM_THRESHOLD_CENTS` | When exceeded, executions are queued as `pending` until a human approves. |
| `CIRCLE_DAILY_CAP_CENTS` | Aggregate cap per day; once exceeded, new executions are rejected. |

When no Circle credentials are present, the service generates deterministic stub transfers and uses `CircleCallbackJob` to mark them completed after a short delay—perfect for hackathon demos. With credentials, the policy gate enforces caps/snoozes while the webhook controller verifies Circle signatures before accepting status updates.

## HawiPay agent loop
- `Agents::HawipayLoop` encapsulates the polling/decision workflow.
- Run once with `bin/hawipay_agent` (used by cron) or wire into Solid Queue via `AgentLoopJob`.
- Every execution + reply is logged to `AgentDecision` for audits, including when auto execution was blocked for manual review.

## Demo + content assets
- `notes/hawipay-demo-plan.md` lists the exact steps for refreshing data, capturing dashboard screenshots, and saving terminal logs.
- `lib/tasks/demo.rake` exposes `hawipay:demo:seed`, `hawipay:demo:metrics`, and `hawipay:demo:timeline` so you can generate repeatable snapshots before recording.
- `script/demo_run.sh` chains the seed + metrics tasks for a one-liner refresh.
- `notes/hawipay-content-drafts.md` holds LinkedIn/Twitter/article copy, while `notes/hawipay-build-log.md` tracks milestones for your retrospective.

## Operations dashboard
Visit `http://localhost:3000/dashboard` to see a lightweight console with:
- Current best opportunity (provider, effective rate, savings bps)
- Recent rate snapshots
- Alert delivery history
- Payment execution log

This page renders even though the app is API-first by using a dedicated `DashboardController` (HTML-only) so you can screen-share the autonomous loop during judging.

## Tests
```bash
bin/rails test
```
Covers the `/rates` and `/opportunities` endpoints to ensure they return the expected JSON structure.

## Reference notes
- Strategy checklist: `~/.openclaw/workspace/notes/hawipay-plan.md`
- Architecture doc: `~/.openclaw/workspace/notes/hawipay-architecture.md`

Next up: wire the rate ingestion + opportunity endpoints, then connect the OpenClaw agent + messaging layer.
