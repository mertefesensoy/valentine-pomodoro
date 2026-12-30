---
id: DOCS-MAP
title: Documentation map
status: approved
date: 2026-10-30
owner: Mert Efe Şensoy
related: [DOCS]
---

# Documentation map

Start here. Every document in the repo is listed below. The rules for writing them are in [DOCS.md](process/DOCS.md).

## Reading order for someone new (human or Claude session)

1. [PRODUCT.md](../PRODUCT.md): who it's for and why
2. [SRS](srs/SRS.md): what it must do
3. [Roadmap](roadmap/ROADMAP.md): where we are, what's next
4. [Architecture](architecture/ARCHITECTURE.md): how it's built, and the [decisions](architecture/adr/README.md) behind it
5. [Test strategy](testing/TEST-STRATEGY.md): how we know it works
6. [CONTRIBUTING.md](../CONTRIBUTING.md): how to work here
7. The current phase plan: [Phase 1 (v1.4)](implementations/2026-10-29-phase1-plan.md)

## Product and design

| Document | What it is |
|----------|------------|
| [PRODUCT.md](../PRODUCT.md) | Users, purpose, positioning, principles (Impeccable `init`) |
| [DESIGN.md](../DESIGN.md) | "The Sticker Diary" design system (seed; regenerated in Phase 1 E4) |
| [LICENSE.md](../LICENSE.md) and [TRADEMARKS.md](../TRADEMARKS.md) | Which licence covers which files (FSL-1.1-ALv2 for the code, CC BY-ND 4.0 for the brand), and the trademark policy |
| [Brand guide](../brand/README.md) | The brand kit: the Same Page mark, lockups, colours, type, Pomo & Doro, every file in every format, rebuilt and checked by `brand/tools/`; CC BY-ND 4.0 |
| [README.md](../README.md) | Project overview and quick start |

## Requirements, roadmap, architecture

| Document | What it is |
|----------|------------|
| [SRS](srs/SRS.md) | Software requirements: as built and to be built, each with an ID, a target and a verification method |
| [Roadmap](roadmap/ROADMAP.md) | Milestones, phases and the status board |
| [Status snapshots](status/2026-10-30-status-2.md) (newest; earlier: [2026-10-30 morning](status/2026-10-30-status.md)) | Dated, evidence-checked status tables, one per status run; the next run reports what moved since the newest |
| [Architecture](architecture/ARCHITECTURE.md) | As-built and target architecture, runtime views, storage keys, risks |
| [ADR index](architecture/adr/README.md) | Architecture decision records |

## Plans (one per phase or initiative)

| Document | Status |
|----------|--------|
| [v2 couples rehaul plan](implementations/2026-10-29-couples-rehaul-plan.md) | Approved 2026-10-29: the master plan for phases 0–7 |
| [Phase 1 (v1.4) plan](implementations/2026-10-29-phase1-plan.md) | Released as 1.4.0 on 2026-11-04 |
| [Phase 1 Stage D plan](implementations/2026-10-30-phase1-stage-d.md) | Done 2026-11-02: D1–D5, the screens in the Sticker Diary design; merged into `rehaul/v2` as `96ce9dd` |
| [Phase 1 Stage E: verify and ship v1.4.0](implementations/2026-11-01-phase1-stage-e.md) | Released 2026-11-04; the TTI numbers are left |
| [Scale plan](scale-plan.md) | 2026-04-20; audited in the rehaul plan §2.3 |
| [Proposal: ticket-cutting (boarding pass)](proposals/ticket-cutting-feature.md) | Folded into Phase 4b (FR-FLY-006) |
| [Evaluation: xtool vs Expo/EAS](proposals/xtool-evaluation.md) | 2026-10-30. Decided: stay on Expo. xtool can't build this app, and its build path breaches Apple's Xcode licence on a non-Mac |

## Implementation records (newest first)

| Date | Record |
|------|--------|
| 2026-12-30 | [Saved database health checks: 14 read-only SQL Editor tabs, their source, and why there are no backups](implementations/2026-12-30-saved-database-health-checks.md) |
| 2026-11-25 | [The Play listing and App content for Android build 1: the owner's fill-in sheet (Data safety, exact alarms, store text, testers' message, the policy's Android paragraph)](implementations/2026-11-25-android-play-listing.md) |
| 2026-11-25 | [Android build 1 for the Play closed test: pairing off on Android, exact alarms (DEF-012), tab insets, ad ids, permissions, and the emulator checks](implementations/2026-11-25-android-build1.md) |
| 2026-11-25 | [1.5.2 on Android: the Play closed test, plan (AN0–AN6): what blocks build 1, and the owner's questions](implementations/2026-11-25-android-closed-test-plan.md) |
| 2026-11-16 | [The iPhone App Store set for 1.5: the iPad set's five close-ups, on iPhone](implementations/2026-11-16-iphone-store-set.md) |
| 2026-11-16 | [Keep each production build's dSYMs: `buildArtifactPaths` in `eas.json`, and a release step to keep the zip](implementations/2026-11-16-keep-dsyms.md) |
| 2026-11-15 | [The iPad 13" App Store set, redone for iPad and Mac visitors: five close-ups with the couple story](implementations/2026-11-15-ipad-store-set.md) |
| 2026-11-15 | [Crash reports audit: how to get a stack trace without a Mac; the builds' dSYMs, MetricKit, and the routes ranked](implementations/2026-11-15-crash-reports-audit.md) |
| 2026-11-15 | [1.5.2 on the Mac: an always-on banner, and the display kept on](implementations/2026-11-15-v152-mac.md) |
| 2026-11-15 | [1.5.2: one note after each focus, and the ad that follows it (DEF-011)](implementations/2026-11-15-v152-note-sheet-once.md) |
| 2026-11-13 | [Mac version audit: the app is already on the Mac App Store as "Designed for iPad"; the routes to a Mac version, ranked](implementations/2026-11-13-mac-version-audit.md) |
| 2026-11-12 | [1.5.1: the screen stays on while a session runs (DEF-010)](implementations/2026-11-12-v151-screen-sleep-fix.md) |
| 2026-11-12 | [Screen sleep audit: why the phone locks itself during a session (DEF-010)](implementations/2026-11-12-screen-sleep-audit.md) |
| 2026-11-04 | [App Store featuring nomination: Meet Pomo & Doro](implementations/2026-11-04-featuring-nomination.md) |
| 2026-11-03 | [URGENT: remove the unused audio background mode before the next submission (DEF-009)](implementations/2026-11-03-def-009-background-audio-mode.md) |
| 2026-11-02 | [v1.4 App Store creative assets: a looping Header and Search Results video](implementations/2026-11-02-app-store-creative-assets.md) |
| 2026-11-01 | [v1.4 App Store screenshots](implementations/2026-11-01-app-store-screenshots.md) |
| 2026-11-01 | [Phase 1 Stage E: verify and ship v1.4.0](implementations/2026-11-01-phase1-stage-e.md) |
| 2026-11-01 | [Phase 1 D5, the assets: Pomo & Doro's tour expressions and their babble](implementations/2026-11-01-phase1-d5-assets.md) |
| 2026-11-01 | [Phase 1 D5: the general tutorial, Pomo & Doro show you around](implementations/2026-11-01-phase1-d5-tutorial.md) |
| 2026-11-01 | [Phase 1 D4, wired in: D4's sounds merged into Stage D and played by Classic](implementations/2026-11-01-phase1-d4-wiring.md) |
| 2026-11-01 | [Phase 1 D3: every string in English and Turkish, a raw-text check, and the in-app language choice](implementations/2026-11-01-phase1-d3-en-tr.md) |
| 2026-10-31 | [Phase 1 D2: Stats, Settings and Notes rebuilt in the Sticker Diary design, the gift screen retired](implementations/2026-10-31-phase1-d2-screens.md) |
| 2026-10-30 | [Phase 1 D4: the SoundCraft sound set, and Fly's loop re-encoded](implementations/2026-10-30-phase1-d4-sounds.md) |
| 2026-10-30 | [Phase 1 D1: Classic rebuilt in the Sticker Diary design, with the v1.4 welcome screen](implementations/2026-10-30-phase1-d1-classic.md) |
| 2026-10-30 | [Phase 1 Stage D (D1–D4): the screens in the Sticker Diary design, plan](implementations/2026-10-30-phase1-stage-d.md) |
| 2026-10-30 | [The repository licence: FSL-1.1-ALv2 for the code, CC BY-ND 4.0 for the brand, a trademark policy](implementations/2026-10-30-repository-licence.md) |
| 2026-10-30 | [The brand kit: `brand/`, after the Cassandra Collective and SuperconducTED kits](implementations/2026-10-30-brand-kit.md) |
| 2026-10-30 | [Phase 1 Stage C: the Sticker Diary design system, display face, Classic brief, art and identity](implementations/2026-10-30-phase1-stage-c-design.md) |
| 2026-10-30 | [Settings: the number pad can be dismissed (DEF-008)](implementations/2026-10-30-settings-keyboard-dismiss.md) |
| 2026-10-30 | [Phase 1 B7: deferred start-up work and an on-device TTI probe](implementations/2026-10-30-phase1-b7-deferred-startup.md) |
| 2026-10-30 | [Phase 1 B6: Expo Router with native tabs](implementations/2026-10-30-phase1-b6-expo-router.md) |
| 2026-10-30 | [Design skills: Apple HIG skill and the full Emil Kowalski pack](implementations/2026-10-30-design-skills.md) |
| 2026-10-30 | [Phase 1 B5: the React Compiler on, its lint rules back to `error`](implementations/2026-10-30-phase1-b5-react-compiler.md) |
| 2026-10-30 | [Phase 1 B4: the re-render refactor](implementations/2026-10-30-phase1-b4-rerender-refactor.md) |
| 2026-10-30 | [Phase 1 B3: Zustand stores, hydrated synchronously](implementations/2026-10-30-phase1-b3-zustand-stores.md) |
| 2026-10-30 | [Documentation system, release history, branch cleanup](implementations/2026-10-30-documentation-system.md) |
| 2026-10-29 | [Phase 1 B2: MMKV and the one-time migration](implementations/2026-10-29-phase1-b2-mmkv-migration.md) |
| 2026-10-29 | [Phase 1 B1b: airports.json as a runtime asset](implementations/2026-10-29-phase1-b1b-airports-asset.md) |
| 2026-10-29 | [Phase 1 B1: lazy Fly Mode](implementations/2026-10-29-phase1-b1-lazy-fly-mode.md) |
| 2026-10-29 | [Phase 1 Stage A: safety nets](implementations/2026-10-29-phase1-stage-a.md) |
| 2026-10-29 | [Android: hide Fly Mode](implementations/2026-10-29-android-hide-fly-mode.md) |
| 2026-10-29 | [Android R8 WorkManager crash](implementations/2026-10-29-android-r8-workmanager-crash.md) |
| 2026-10-29 | [CI first run lint fix](implementations/2026-10-29-ci-first-run-lint-fix.md) |
| 2026-10-29 | [Expo SDK 54 → 58 upgrade](implementations/2026-10-29-expo-sdk-58-upgrade.md) |
| 2026-10-29 | [Phase 0: foundation](implementations/2026-10-29-phase0-foundation.md) |
| 2026-05-05 | [AIRMap insert-subview crash fix](implementations/2026-05-05-airmap-insert-subview-crash-fix.md) |
| 2026-04-20 | [Plane driven by the clock](implementations/2026-04-20-plane-clock-driven.md) |
| 2026-04-20 | [MapView nil-child fix](implementations/2026-04-20-mapview-nil-child-fix.md) |
| 2026-04-20 | [Camera simplification](implementations/2026-04-20-camera-simplification.md) |
| 2026-04-19 | [Timer unification (`useSessionClock`)](implementations/2026-04-19-timer-unification.md) |
| 2026-04-19 | [Sheet two-snap](implementations/2026-04-19-sheet-two-snap.md) |
| 2026-04-19 | [Camera: five modes](implementations/2026-04-19-camera-five-modes.md) |
| 2026-04-17 | [Landscape and Fly sheet](implementations/2026-04-17-landscape-and-fly-sheet.md) |
| 2026-04-17 | [Fly Mode iOS bugs](implementations/2026-04-17-fly-mode-ios-bugs.md) |
| 2026-04-17 | [App Store update check](implementations/2026-04-17-app-store-update-check.md) |
| — | [Template for new records](implementations/_TEMPLATE.md) |

## Testing

| Document | What it is |
|----------|------------|
| [Test strategy](testing/TEST-STRATEGY.md) | Levels, tools, guards, gates, the device-check protocol |
| [Traceability](testing/TRACEABILITY.md) | Generated: requirement → tests → docs |
| [Device-check backlog](device-check-backlog.md) | The legacy Fly Mode device checks (retired by Phase 4c) |
| [Baselines 2026-10-29](baselines/2026-10-29/) | Lint, expo-doctor and website Lighthouse at the start of the rehaul |

## Process

| Document | What it is |
|----------|------------|
| [CONTRIBUTING.md](../CONTRIBUTING.md) | How to work here: plan, branch, test, document, commit |
| [Documentation conventions](process/DOCS.md) | Front-matter, IDs, statuses, backlinks, the checker |
| [Branching model](process/BRANCHING.md) | Trunk-based with release tags |
| [Release process](process/RELEASE.md) | Versions, tags, the release checklist, expiring credentials |
| [Design workflow](process/DESIGN-WORKFLOW.md) | Which design skill owns which layer (Impeccable, Apple HIG, Emil Kowalski), the per-screen pipeline, precedence when they disagree |
| [CHANGELOG.md](../CHANGELOG.md) | Every version since 1.0.0 |

## History and archive

| Document | What it is |
|----------|------------|
| [v1 plan, 2026-01-07](history/2026-01-07-v1-plan.md) | The plan v1 was built from (a copy of the out-of-repo `PLAN.md`) |
| [DECISIONS.md](../DECISIONS.md) | The v1 decision log; its decisions now live as ADRs |
| [Phase 4 test guide](archive/PHASE4_TEST.md) | Archived; superseded by the test strategy |
| [privacy-policy.md](../privacy-policy.md) | The privacy policy, in English and Turkish (NFR-PRIV-002) |

## Backlinks
<!-- backlinks:start -->
- [Changelog](../CHANGELOG.md)
- [Contributing](../CONTRIBUTING.md)
- [Valentine Pomodoro](../README.md)
- [Docs as code, with generated backlinks and traceability](architecture/adr/0040-docs-as-code-generated-backlinks.md)
- [Documentation system, release history and branch cleanup](implementations/2026-10-30-documentation-system.md)
- [Documentation conventions](process/DOCS.md)
- [Requirements traceability (generated)](testing/TRACEABILITY.md)
<!-- backlinks:end -->
