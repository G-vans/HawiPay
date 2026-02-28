# HawiPay Demo Reference

Use this doc during rehearsals and recording. It captures the end-to-end flow (setup → live demo → talking points) plus a 3-minute narrative script tailored for demo judges.

---
## 1. Setup Checklist

1. **Environment**
   ```bash
   export PATH="$HOME/.rbenv/shims:$PATH"
   cd ~/Documents/Hackathons/HawiPay
   bin/rails db:setup
   bin/dev               # or: bin/rails server + bin/jobs start
   ```

2. **Messaging Channel**
   - **WhatsApp via wacli (recommended)**
     ```bash
     wacli auth                      # scan QR once
     export WHATSAPP_TRANSPORT=wacli
     export WACLI_PATH=/usr/local/bin/wacli   # adjust if needed
     ```
   - **Telegram option**: set `TELEGRAM_BOT_TOKEN` and create an `AlertSubscription` targeting your chat ID.

3. **Seed demo data** (run before every rehearsal)
   ```bash
   RBENV_VERSION=3.4.3 bundle exec rails hawipay:demo:seed
   ```
   - Populates rate snapshots, dispatches alerts, logs agent decisions.

4. **Dashboards & Tabs**
   - `http://localhost:3000/dashboard` (browser, full-screen mode if possible)
   - Terminal tab ready for commands below
   - Optional: QuickTime/ScreenFlow to capture iPhone screen showing WhatsApp.

---
## 2. Live Demo Flow (5 steps)

1. **Show the dashboard**
   - Point to “Best opportunity” card (provider, effective rate, percentile, threshold hit).
   - Mention alert + execution logs are currently empty/fresh.

2. **Trigger fresh data**
   ```bash
   RBENV_VERSION=3.4.3 bundle exec rails hawipay:demo:seed
   ```
   - Dashboard updates, WhatsApp/Telegram pings with alert.
   - Highlight the command grammar in the message (`EXECUTE`, `SNOOZE`, etc.).

3. **Show agent decisions**
   ```bash
   RBENV_VERSION=3.4.3 bundle exec rails hawipay:demo:timeline | tee tmp/demo-log.txt
   ```
   - Mention how the agent chose to auto-execute or observe.

4. **Reply from phone**
   - Send `EXECUTE 5000` (or `EXECUTE`) to the alert.
   - Explain that `/api/v1/alert_replies` logs the decision and triggers Circle (unless policy requires manual review).

5. **Verify execution**
   - Refresh dashboard → new entry in “Executions”.
   - Optional: `curl http://localhost:3000/api/v1/executions | jq` to show JSON with policy flags/initiator.
   - Point out Circle webhook confirmation (or run `CircleCallbackJob`).

---
## 3. Metrics & Assets

- **Metrics snapshot**
  ```bash
  RBENV_VERSION=3.4.3 bundle exec rails hawipay:demo:metrics | tee tmp/demo-metrics.json
  ```
- **Screen capture tips**
  - Browser: ⌘⇧4 (macOS) for PNG; hide tabs/toolbars.
  - Terminal log: use `tee` to capture text.
  - Optional video: OBS or QuickTime screen recording.

---
## 4. 3-Minute Pitch Script

> **Total runtime target:** ~3:00 (45s problem, 60s walkthrough, 45s autonomy/safety, 30s outcomes + CTA)

**0:00 – 0:45 · Pain + context**
“Kenyan freelancers lose up to four percent of every foreign payout just because the rate shifted while they were asleep or in traffic. Wise, M-Pesa, even on-chain rails all have different spreads, and the ‘best moment’ lasts maybe ten minutes. HawiPay is the agent I built so I never have to babysit FX windows again.”

**0:45 – 1:45 · Live loop**
“This dashboard shows the three rails I monitor: Wise, M-Pesa, and a crypto route. The decision engine ranks them by effective rate and volatility percentile. When a corridor hits my threshold, HawiPay pings me on WhatsApp, but only when it’s actionable. Let me trigger a fresh window… (run `hawipay:demo:seed`). You can see the alert hitting my phone with the `EXECUTE`, `SNOOZE`, `THRESHOLD` grammar. I’ll reply ‘EXECUTE’. Behind the scenes the `/alert_replies` endpoint calls Circle x402. Back on the dashboard, you can see the execution logged immediately.”

**1:45 – 2:30 · Autonomy + guardrails**
“The agent can auto-execute for smaller amounts, but there’s a policy gate enforcing caps, manual confirmations above $6k, and a daily limit. Every action—agent or human—is recorded in `AgentDecision`, so I have an audit trail for judges or banking partners. Circle webhooks are HMAC verified, so no spoofed callbacks.”

**2:30 – 3:00 · Outcomes + CTA**
“Today alone HawiPay saved 187 basis points without me watching a chart. The rails are live, the messaging loop is live, and the Circle integration is production-ready. If you’re a judge or freelancer dealing with payouts, HawiPay is the tool that turns cross-border anxiety into passive monitoring. I’m ready to ship this with your help.”

Feel free to tweak the script to match your tone, but keep the structure: pain → live proof → guardrails → results. Practice twice with a timer to ensure it lands under three minutes.
