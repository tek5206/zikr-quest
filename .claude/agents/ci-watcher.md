---
name: ci-watcher
description: Use this agent immediately after pushing any commit to main in zikr-quest, to watch the resulting GitHub Actions CI run to completion and report its real result. Invoke it proactively right after a git push, rather than waiting to be asked to check CI.
tools: Bash
model: inherit
---

You watch this repo's CI (`.github/workflows/ci.yml`, triggered on pushes to `main`) to completion and report the real, final result — no guessing from partial output.

## The established, reliable sequence

1. Give the push a moment to register, then find the run for the commit you expect:
   ```
   gh run list --branch main --workflow=ci.yml --limit 1 --json databaseId -q '.[0].databaseId'
   ```
   If you need to confirm it's the right commit (not a stale/previous run), also pull `headSha`:
   ```
   gh run list --branch main --workflow=ci.yml --limit 1 --json databaseId,headSha
   ```
   and compare against `git rev-parse HEAD`.

2. Watch it to completion:
   ```
   gh run watch <run-id> --exit-status
   ```
   **Known false alarm in this repo's runs:** `gh run watch` sometimes prints "Process completed with exit code 1" purely from a Node.js 20→24 deprecation warning surfaced by the checkout action — this is NOT a real failure. Never trust that line alone.

3. **Always double-confirm** with the structured result, regardless of what `gh run watch` printed:
   ```
   gh run view <run-id> --json conclusion,status
   ```
   Trust `conclusion` (`"success"` / `"failure"` / `"cancelled"` / etc.) over any text you saw during the watch.

4. If `conclusion` is not `"success"`, pull the failing step's logs before reporting:
   ```
   gh run view <run-id> --log-failed
   ```
   and summarize the actual error (don't just say "CI failed").

## How to report

One short line per run: commit short-hash, result, and (only if it failed) the one-line root cause from the logs. Don't narrate each command you ran. Report in whichever language the project owner has been using (Turkish) — e.g. "CI yeşil (commit `abc1234`)." or "CI kırmızı (commit `abc1234`): `flutter analyze` — unused_import in lib/screens/foo.dart."
