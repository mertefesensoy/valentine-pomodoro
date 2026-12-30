---
id: IMPL-2026-12-30-saved-database-health-checks
title: "Saved database health checks in the SQL Editor"
status: done
date: 2026-12-30
owner: Mert Efe Şensoy
related: [IMPL-2026-11-05-phase2-plan, IMPL-2026-11-05-phase2-b4-startup-reports, IMPL-2026-11-07-phase2-f5-submission, SRS]
---

# 2026-12-30 — Saved database health checks in the SQL Editor

**Status:** Done. **The database still has no backups, by the owner's choice** (§5).
**Branch:** `chore/nightly-database-backups`, cut from `d0f8521` (`master`). Its name comes from the backup work that was dropped the same day.

---

## 1. Problem / Motivation

The owner had no quick way to see whether the live database is healthy, and asked on 2026-12-30 for saved SQL Editor queries "so i can know the database is safe, secure and running", and whether the app's start-up reports still arrive.

The same request included "set up backups". That was built, then cancelled by the owner before any backup ran: "i changed my mind about the backup we don't need that". §5 records what that leaves.

## 2. What Changed

| File | Change |
|------|--------|
| `scripts/db-health/01…14-*.sql` | The saved health checks' source, one file per tab, so a change to one is reviewed like code. |
| `docs/implementations/2026-12-30-saved-database-health-checks.md` | This record. |
| `docs/README.md` | Its index row. |
| `docs/srs/SRS.md`, `docs/testing/TRACEABILITY.md` | Links back to this record, written by `check-docs.mjs --write`. |
| Supabase dashboard, SQL Editor | The 14 saved, favorited, read-only queries. |

Nothing in the app, the database's schema, the privacy policy or the deploy workflow changes.

## 3. Implementation Approach

Each query is one read-only `select` that answers one question, returns a plain status with the numbers behind it where there's a right answer, and starts with a comment saying what a good answer looks like. None returns a note's text, a name or an IP address.

| Tab | What it answers |
|-----|-----------------|
| 01 Overall health (start here) | Is everything all right? Eleven checks, with problems first and the tab to open next |
| 02 Running right now | Who is connected, and is anything stuck? |
| 03 Analytics arriving | Are start-up reports still coming in, day by day? |
| 04 App opening speed | How fast does each build open? |
| 05 Focus activity | Are paired people focusing? |
| 06 Accounts and pairing | How many people and couples are there? |
| 07 Love note delivery | Are notes being shown? Never what they say |
| 08 Table security | Who can read or write each table? |
| 09 Function security | Who can call each function? |
| 10 Spam watch | Is anything arriving in unusual numbers? |
| 11 Scheduled jobs | Did the database's own clean-up jobs run? |
| 12 Size and cleanup | How much of the Free plan's 500 MB is used? |
| 13 Speed | How fast does the database answer the app? |
| 14 Data integrity | Are there rows that shouldn't exist? |

The files in `scripts/db-health/` are the source. The dashboard holds copies, so change the file first, then paste it over the saved tab. Tab 09 lists the functions signed-in people may call, so a new one shows ⚠️ until it's added there on purpose.

## 4. Mathematical / Statistical Details

The checks are counts, sums and averages compared with fixed limits, each written in its own file. One limit needs its reason recorded:

**Tab 07 warns at 5 sessions without a note.** For each reader with waiting notes, it counts the focus sessions finished on later days in which no note was shown. The app shows one waiting note per finished session, and only with the app open, so one or two sessions prove little. On 2026-12-30 two readers had each finished one such session. The app not being in front would explain it, but that wasn't confirmed, so the tab shows the count.

## 5. Design Decisions

| Decision | Alternatives considered | Why this one |
|----------|------------------------|--------------|
| **No backups** | A nightly encrypted backup in a private GitHub repository, built and then dropped; a scheduled task on the owner's PC; Supabase Pro, which keeps 7 days | **The owner's choice.** The risk that stays: a bad SQL line, a bad migration or a lost project can't be undone, so check any `delete`, `update` or migration on a copy first |
| The published privacy policy is unchanged | Publish the drafted backup paragraph | Without backups, "deleted straight away" stays true. If backups ever start, the policy has to change first |
| Saved queries, with their source in this repository | A dashboard page; only the dashboard's copies | The owner asked for SQL Editor tabs. Files here can be reviewed and restored |
| Read-only selects with no names, note text or IP addresses | Showing full rows | The policy says notes are read only to fix a problem, and a health check doesn't need them |

**What became of the dropped backup.** No backup was ever made, and nobody's data left Supabase. On 2026-12-30 its folder and its encryption key were deleted from the owner's PC. The owner kept the private repository `valentine-pomodoro-backups`, since backups may start in the future: it holds only scripts, with no backup files or secrets, and both of its workflows are switched off. The certificate in it matches the deleted key, so **anyone restarting it must make a new key pair first**, or its backups could never be opened. Its scripts have only had a syntax check, so its rehearsal has to pass on GitHub first, and the privacy policy has to mention backups before the first real run.

## 6. Verification

- [x] Every saved query runs without an error on the live database, and each saved copy matches its file and is a favorite, checked after a reload (2026-12-30).
- [x] Tabs 11 and 14 had only their comments edited after that check, once backups were dropped. Both saved copies match their files again after a reload, and tab 14 is still a favorite; the queries themselves are unchanged.
- [x] Start-up reports still arrive: 9 on 2026-12-30, on 23 of the last 30 days, and every call in the last 24 hours was accepted.
- [x] Both backup workflows show `disabled_manually`, and the repository holds 0 artifacts and 0 secrets.
- [x] The backup's folder and encryption key are gone from the owner's PC.
- [x] `git diff master -- privacy-policy.md` is empty.
- [x] `node scripts/docs/check-docs.mjs` passes.

## 7. Related Docs

- [Phase 2 plan](2026-11-05-phase2-plan.md): §0.4, the Free plan and its lack of backups
- [Start-up reports](2026-11-05-phase2-b4-startup-reports.md): what tabs 03 and 04 read
- [F5's record](2026-11-07-phase2-f5-submission.md): shipping on the Free plan
- [SRS](../srs/SRS.md): NFR-SEC-001, NFR-PRIV-001
