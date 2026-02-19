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

## Reference notes
- Strategy checklist: `~/.openclaw/workspace/notes/hawipay-plan.md`
- Architecture doc: `~/.openclaw/workspace/notes/hawipay-architecture.md`

Next up: wire the rate ingestion + opportunity endpoints, then connect the OpenClaw agent + messaging layer.
