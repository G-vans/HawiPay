# HawiPay Build Log

## 2026-02-27
- Resumed HawiPay after finishing voc_radar. Added rate-ingestion observability (Faraday retries, JSON logs) and richer decision analytics (percentiles, volatility, corridor thresholds).
- Upgraded alert transports + reply handling: WhatsApp/Telegram adapters, `Alerts::ReplyParser`, dispatcher instrumentation, and `/api/v1/alert_replies` for EXECUTE/SNOOZE/THRESHOLD/SUMMARY commands.
- Built the HawiPay agent loop (`Agents::HawipayLoop`, `AgentLoopJob`, `bin/hawipay_agent`) with snooze + threshold prefs, plus `AgentDecision` audit logs.
- Implemented Circle policy gate + webhook verification: real `Payments::CircleClient`, auto-exec caps, manual approval flow, and HMAC checking on callbacks. Test suite expanded to 19 cases.
- Created demo/content scaffolding (this log, demo plan, metrics tasks) to kick off Task 6 deliverables.
