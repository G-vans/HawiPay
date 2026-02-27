# HawiPay TODO

Track remaining work from the architecture + rollout plan. Update as tasks move.

## 1. Rate Ingestion & Observability
- [ ] Plug real credentials + HTTP clients into Wise, M-Pesa proxy, and crypto fetchers
- [x] Add retry/backoff + structured logging per fetcher *(Faraday retry + JSON instrumentation in `RateFetchers::BaseFetcher`)*
- [x] Expose polling metrics (latency, success rate) via Prometheus/logger *(ActiveSupport::Notifications + `config/initializers/rate_observability.rb`)*

## 2. Decision Engine Depth
- [x] Extend `Decision::OpportunityBuilder` with volatility percentiles + configurable thresholds *(percentile/threshold fields surfaced via API presenter)*
- [x] Persist historical spreads/percentiles for dashboard charts *(analytics columns on `rate_snapshots` + `RateSnapshots::AnalyticsCalculator`)*
- [x] Document corridor-specific rules in code comments/tests *(inline docstring in `OpportunityBuilder` + integration test asserting thresholds)*

## 3. Alert Transports & Reply Grammar
- [x] Finish WhatsApp adapter (wacli + API modes) and wire env vars *(adapter now auto-selects transport, raises on misconfig, and renders command hints)*
- [x] Finish Telegram bot adapter + chat ID storage *(adapter upgraded with command hints + real HTTP delivery)*
- [x] Implement reply parser (`EXECUTE`, `SNOOZE`, `THRESHOLD +/-X`, `SUMMARY`) *(see `Alerts::ReplyParser` + tests)*
- [x] Ensure AlertDispatchJob fans out to real transports and logs delivery outcomes *(dispatcher instrumentation + JSON logs via `alerts.dispatch` events)*

## 4. OpenClaw Agent Workflow
- [x] Build HawiPay agent/skill that polls `/api/v1/opportunities` *(see `Agents::HawipayLoop`, `AgentLoopJob`, and `bin/hawipay_agent` runner)*
- [x] Encode per-user prefs (thresholds, auto-exec) and audit logs for decisions *(new subscription fields, snooze/threshold offsets, `AgentDecision` + logger)*
- [x] Hook agent responses to alert replies (execute/hold/etc.) *(WhatsApp/Telegram replies POST to `/api/v1/alert_replies` handled by `Alerts::ReplyHandler`)*

## 5. Circle x402 Integration
- [x] Replace stubbed `Payments::ExecutionService` with real Circle API calls (signing + profile ID) *(policy gate + `Payments::CircleClient` now honor wallet IDs, destinations, and manual approval states)*
- [x] Verify webhook signatures + add transfer caps + dual-confirm rules *(HMAC verification + `Payments::PolicyGate` enforcing caps/manual review + snooze logic)*
- [x] Expand tests covering happy paths + failure escalations *(see `api_v1_executions_test`, `api_v1_circle_callbacks_test`, `payments/policy_gate_test`)*

## 6. Demo & Content Assets
- [ ] Capture dashboard screenshots + terminal logs of end-to-end run *(see `notes/hawipay-demo-plan.md` for the asset checklist + commands)*
- [x] Collect metrics: alert counts, savings vs baseline, execution latency *(`lib/tasks/demo.rake` + `script/demo_run.sh`)*
- [x] Draft LinkedIn/Twitter threads + long-form article per plan *(copy lives in `notes/hawipay-content-drafts.md`)*
- [x] Maintain build log (date, milestone, lesson) for future posts *(started `notes/hawipay-build-log.md` with latest progress)*
