# HawiPay Content Drafts

## LinkedIn / Newsletter Outline
1. **Hook:** “Kenyan freelancers lose up to 4% of a payout just by processing it at the wrong hour. I built HawiPay so I never have to babysit FX windows again.”
2. **Problem Snapshot:**
   - Mid-market GBP→KES swings >2% daily.
   - Wise + M-Pesa fees compound the pain.
   - Humans can’t stare at dashboards 24/7.
3. **Solution Tour:**
   - Rails backend polling Wise, M-Pesa, on-chain (Solid Queue jobs).
   - Decision engine ranks routes by effective rate + volatility percentile.
   - OpenClaw agent pings WhatsApp/Telegram only when a threshold is breached.
   - Circle x402 integration auto-executes (with policy gates + manual override).
4. **Results:**
   - 4 auto executions in the last 24h, saving 312 bps over baseline.
   - Manual confirmations kicked in only for amounts >$6k.
5. **CTA:** “If you run cross-border payouts, reply ‘HawiPay’ and I’ll share the repo/demo.”

## Twitter / Threads (copy-ready)
1. “Freelancers in Nairobi shouldn’t lose 4% waiting for Wise + M-Pesa to align. I wired Rails 8 + OpenClaw + Circle so the agent pings me (and executes) only when GBP→KES is 🔥. Quick build log 🧵👇”
   - Tweet 2: “Rates stream in via Solid Queue jobs (Wise/M-Pesa/on-chain). We normalize to effective rates + percentile ranks so the agent has context.”
   - Tweet 3: “Alerts hit WhatsApp/Telegram with a mini command grammar: `EXECUTE`, `SNOOZE`, `THRESHOLD +0.2%`. Replies call a Rails endpoint that logs every decision.”
   - Tweet 4: “When the corridor hits my target, the agent submits a Circle x402 transfer. Policy gate enforces auto caps + HMAC verifies callbacks. Saved 312 bps today.”
   - Tweet 5: “Full demo + dashboard screenshots coming this weekend. Want early access? DM ‘HawiPay’.”

## Long-form Article Skeleton
- **Title:** “Teaching an autonomous agent to babysit FX windows for Kenyan freelancers.”
- **Section 1 – Pain math:** Show GBP→KES volatility chart, explain how fees stack.
- **Section 2 – Architecture:** Diagram rails services → OpenClaw agent → messaging → Circle.
- **Section 3 – Decision engine:** Percentiles, thresholds, snoozes, and why bps beat gut feeling.
- **Section 4 – Agent workflow:** Command grammar, audit trails, manual overrides.
- **Section 5 – Execution safety:** Circle policy gate, webhook signatures, transfer caps.
- **Section 6 – Outcomes + learnings:** Real metrics (alerts sent, savings) + what’s next (multi-corridor, treasury automation).

Use this file as the source of truth—copy/paste snippets into LinkedIn/Twitter/Substack when you’re ready to publish.
