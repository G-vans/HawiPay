# HawiPay TODO

Track remaining work from the architecture + rollout plan. Update as tasks move.

## 1. Rate Ingestion & Observability
- [ ] Plug real credentials + HTTP clients into Wise, M-Pesa proxy, and crypto fetchers
- [x] Add retry/backoff + structured logging per fetcher *(Faraday retry + JSON instrumentation in `RateFetchers::BaseFetcher`)*
- [x] Expose polling metrics (latency, success rate) via Prometheus/logger *(ActiveSupport::Notifications + `config/initializers/rate_observability.rb`)*

## 2. Decision Engine Depth
- [x] Extend `Decision::OpportunityBuilder` with volatility percentiles + configurable thresholds *(percentile/threshold fields surfaced via API presenter)*
- [x] Persist historical spreads/percentiles for dashboard charts *(analytics columns on `rate_snapshots` + `RateSnapshots::AnalyticsCalculator`)*
- [ ] Document corridor-specific rules in code comments/tests

## 3. Alert Transports & Reply Grammar
- [ ] Finish WhatsApp adapter (wacli + API modes) and wire env vars
- [ ] Finish Telegram bot adapter + chat ID storage
- [ ] Implement reply parser (`EXECUTE`, `SNOOZE`, `THRESHOLD +/-X`, `SUMMARY`)
- [ ] Ensure AlertDispatchJob fans out to real transports and logs delivery outcomes

## 4. OpenClaw Agent Workflow
- [ ] Build HawiPay agent/skill that polls `/api/v1/opportunities`
- [ ] Encode per-user prefs (thresholds, auto-exec) and audit logs for decisions
- [ ] Hook agent responses to alert replies (execute/hold/etc.)

## 5. Circle x402 Integration
- [ ] Replace stubbed `Payments::ExecutionService` with real Circle API calls (signing + profile ID)
- [ ] Verify webhook signatures + add transfer caps + dual-confirm rules
- [ ] Expand tests covering happy paths + failure escalations

## 6. Demo & Content Assets
- [ ] Capture dashboard screenshots + terminal logs of end-to-end run
- [ ] Collect metrics: alert counts, savings vs baseline, execution latency
- [ ] Draft LinkedIn/Twitter threads + long-form article per plan
- [ ] Maintain build log (date, milestone, lesson) for future posts
