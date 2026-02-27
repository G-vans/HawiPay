# HawiPay Demo + Asset Plan

A quick checklist for capturing the visuals and logs we need for the launch story. Pair this with `script/demo_run.sh` to automate the data refresh before recording.

## 1. Prep the environment
- Start the stack: `bin/dev` (Rails + Solid Queue jobs) or `bin/rails server` + `bin/jobs start` manually.
- In a second terminal, run `script/demo_run.sh` to seed fresh rate snapshots, subscriptions, alert events, and executions. This ensures the dashboard has live-looking data.
- Optional: export real env vars (`WISE_API_KEY`, `MPESA_RATES_URL`, `CIRCLE_*`) so the demo reflects live rails rather than stubs.

## 2. Capture dashboard screenshots
| Asset | Steps |
| --- | --- |
| Dashboard overview | Visit `http://localhost:3000/dashboard`, wait for the cards to populate (best opportunity, alert history, execution log), then use your OS shortcut (⇧⌘4 on macOS) to grab a PNG. |
| API drilldown | Hit `http://localhost:3000/api-docs` (if using RSwag) or `curl localhost:3000/api/v1/opportunities | jq` in a terminal, then copy the JSON snippet into your post. |

Tips:
- Toggle dark/light mode in your browser so you can share both on socials.
- Hide browser chrome (⌘⇧F in Safari/Chrome) to keep focus on HawiPay.

## 3. Record terminal logs
1. In a clean terminal tab, run `TAIL=1 bin/rails hawipay:demo:timeline` (or just `bin/rails hawipay:demo:timeline`) to print the last 20 agent decisions.
2. Pipe the command through `tee demo-log.txt` so you can attach the raw log to the post: `bin/rails hawipay:demo:timeline | tee tmp/demo-log.txt`.
3. For video snippets, `asciinema rec tmp/hawipay.cast -- bin/rails hawipay:demo:seed` captures the seeding loop.

## 4. Metrics for captions
- `bin/rails hawipay:demo:metrics` prints JSON of alerts dispatched, savings bps, execution latency, etc. Copy-paste the snippet into graphics or quote it directly.
- `bin/rails hawipay:demo:seed` can be re-run before every capture to refresh the dataset (idempotent for the main corridor).

## 5. Suggested narrative flow
1. **Pain** – show the dashboard banner with “GBP→KES window open” callout.
2. **Loop** – overlay the terminal log showing `auto_execute` decisions.
3. **Win** – share the metrics JSON (“Saved 312 bps, 4 executions today”).
4. **CTA** – include the LinkedIn/Twitter copy skeletons from `notes/hawipay-content-drafts.md`.

Once screenshots + logs are captured, drop them into `assets/demo/` (gitignored by default) so you can reuse them across posts.
