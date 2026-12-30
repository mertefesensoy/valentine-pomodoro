---
id: SRS
title: Software Requirements Specification — Valentine Pomodoro v2 (couples rehaul)
status: approved
date: 2026-10-30
owner: Mert Efe Şensoy
related: [ARCHITECTURE, ROADMAP, TEST-STRATEGY, IMPL-2026-10-29-couples-rehaul-plan, IMPL-2026-10-29-phase1-plan]
---

# Software Requirements Specification

**Product:** Valentine Pomodoro (working name; the v2 public name is TBD, see §6), bundle id `com.bengisu.valentinepomodoro`.
**Version of this document:** 1.1, 2026-11-02. The change history is in §7.
**Structure:** follows ISO/IEC/IEEE 29148:2018 (software requirements specification), trimmed to what a two-person product needs.

This document says **what** the product must do, testably. It does not say **how**: that is in the [architecture](../architecture/ARCHITECTURE.md) and its [decision records](../architecture/adr/README.md). It also does not say **when**: that is in the [roadmap](../roadmap/ROADMAP.md). Every requirement still carries a target phase, so the two can be cross-checked.

---

## 1. Introduction

### 1.1 Purpose

To define, in one place, everything Valentine Pomodoro must do as it grows from a single-user Pomodoro gift app (v1.3.1, on the App Store) into a public **couples study app**: two people pair once, study together in one shared, synced timer, and see that time turn into something cute they grew together.

It is written for the owner (Mert Efe Şensoy) and for every Claude session working on the code. Each requirement has a stable ID that plans, commits, tests and implementation records cite (see [conventions](../process/DOCS.md#3-ids)).

### 1.2 Scope

**In scope:**

- **As built:** the iOS app as it exists on `rehaul/v2`. This is v1.3.1 behaviour plus the Phase 0 and Phase 1 changes, which are listed with status `implemented`.
- **To be built:** the v2 rehaul, phases 1–7 of the [rehaul plan](../implementations/2026-10-29-couples-rehaul-plan.md#7-roadmap). That covers the redesign, the local re-architecture, accounts and pairing, the shared room and presence, the five modes, the couple subscription with capped free-tier ads, the web app and launch.
- Android, deferred as a whole (§2.6, [CON-003](#con-003)); its requirements are kept with status `deferred`.

**Out of scope:**

- Groups larger than two
- An Apple Watch app
- An AI study buddy

These were rejected in the [rehaul plan §3.5](../implementations/2026-10-29-couples-rehaul-plan.md#35-ideas-and-themes-audit-you-asked-for-new-ideas).

### 1.3 Product perspective

| | Today (v1.3.1, App Store since 2026-05-11) | Target (v2) |
|--|--|--|
| Users | One person (built as a gift for Bengisu) | University-age couples, long-distance first ([PRODUCT.md](../../PRODUCT.md)) |
| Data | On the device only (AsyncStorage) | Local-first; cloud sync for pairs (Supabase) |
| Modes | Classic, Fly Mode (a real map) | Classic, Shared Garden, Fly Together (an illustrated map; the real map stays as a Plus extra), Study-date Room, Shared Pet |
| Money | Capped AdMob interstitials | Couple subscription ("Plus") plus capped free-tier ads |
| Platforms | iOS (an Android 1.0.1 build once shipped) | iOS first, then the full web app; Android when Google Play's closed-test rule can be met |

### 1.4 Definitions

| Term | Meaning |
|------|---------|
| Session | One timed phase (focus, short break or long break) with a start, an end and a state |
| Cycle | Focus sessions counted toward the next long break (`longBreakEvery`) |
| Slot | One of the two independent clock states (Pomodoro, Fly) in the v1 session clock |
| Couple | Exactly two paired users sharing a room, a streak, progress and an entitlement |
| Shared room | A couple's live session space: one clock that both phones display |
| Presence | A partner's live status (focusing, break, idle, away) and intention |
| Plus | The paid tier. One purchase unlocks it for both partners |
| Credit | The focus minutes counted for a user from a session |
| Day key | `YYYY-MM-DD` in the user's local time (v1), or in the couple's `home_tz` (v2 couple stats) |
| CNG | Continuous Native Generation: native projects are generated from `app.json` at build time |

### 1.5 References

| Ref | Document |
|-----|----------|
| PLAN-REHAUL | [v2 rehaul plan](../implementations/2026-10-29-couples-rehaul-plan.md) (approved 2026-10-29) |
| PLAN-PHASE1 | [Phase 1 (v1.4) plan](../implementations/2026-10-29-phase1-plan.md) (approved 2026-10-29) |
| PRODUCT | [PRODUCT.md](../../PRODUCT.md): users, purpose, principles |
| DESIGN | [DESIGN.md](../../DESIGN.md): "The Sticker Diary" design system |
| ARCH | [Architecture](../architecture/ARCHITECTURE.md) and [ADRs](../architecture/adr/README.md) |
| TEST | [Test strategy](../testing/TEST-STRATEGY.md) and [traceability](../testing/TRACEABILITY.md) |
| v1 | [Original v1 plan, 2026-01-07](../history/2026-01-07-v1-plan.md), [DECISIONS.md](../../DECISIONS.md) |

---

## 2. Overall description

### 2.1 Product functions (summary)

1. A drift-free Pomodoro timer with focus, short and long breaks, presets and notifications.
2. Stats, a daily goal and a streak.
3. Love notes. In v2 they are written by your partner.
4. Fly Mode: a timed flight between two airports.
5. Settings, themes, EN/TR, sound and haptics.
6. Accounts (optional for solo use), pairing by invite link or code.
7. A shared room: one timer for both partners, with presence, intentions and cheers.
8. Five modes that turn shared focus into rewards that never punish.
9. Plus: one purchase for the couple; capped ads for free users.
10. A web app plus the marketing site with invite pages.

### 2.2 User classes

| Class | Description | Needs |
|-------|-------------|-------|
| **Existing v1 user** | Installed v1.x; on-device data only; may never create an account | An update that never loses data or forces a sign-in ([FR-MIG-001](#fr-mig-001), [FR-ACC-001](#fr-acc-001)) |
| **Solo user** | Uses the timer alone, with or without an account | The full timer, stats and Classic, all free |
| **Couple member** | One of two paired users; often long-distance, in different time zones | A shared clock, presence, low-friction pairing, a fair streak |
| **Plus buyer** | The partner who pays | Plus unlocked for both, and kept by the buyer on unpairing |
| **Gift giver** | Buys Plus for a partner | A gift reveal (the heritage feature, [FR-MON-006](#fr-mon-006)) |

### 2.3 Operating environment

- **iOS 16.4 or later** (the Expo SDK 58 minimum), iPhone and iPad, portrait and landscape.
- **Macs with Apple silicon (M1 or later, macOS 12 or later)**, as the iPad app in a resizable window ("Designed for iPad"). It's the same binary. Apple offers it there by default, and the store listed it there on 2026-11-13 ([the Mac audit](../implementations/2026-11-13-mac-version-audit.md)). Since 1.5.2, the app tells a Mac apart only for its banner and its display (FR-ADS-003, FR-TMR-011).
- **Web (Phase 6):** current Safari, Chrome, Firefox and Edge.
- **Android (deferred):** the targets in [§3b of the Phase 1 plan](../implementations/2026-10-29-phase1-plan.md#3b-deferred-android-after-v14).

### 2.4 Design and implementation constraints

#### CON-001
**Stack.** Expo SDK 58 (React Native 0.88, React 19.3, the New Architecture, Hermes v1), TypeScript strict mode, with native projects generated by CNG. Source: [SDK 58 upgrade](../implementations/2026-10-29-expo-sdk-58-upgrade.md).

#### CON-002
**Backend.** Supabase (Postgres, Auth, Realtime, Edge Functions, Storage, pg_cron). No self-hosted servers. Source: PLAN-REHAUL §0.

#### CON-003
**iOS first.** v1.4 ships to iOS only. Android waits until Google Play's rule for new personal accounts can be met: at least 12 testers opted in to a closed test for 14 consecutive days. Source: PLAN-PHASE1 §0.

#### CON-004
**No Mac for building.** Every iOS build and device check goes through EAS Build and TestFlight, each with the owner's go-ahead. Since 2026-11-15, the owner has an Apple silicon Mac for TestFlight checks of the Mac app, but none for building or for Xcode.

#### CON-005
**Store rules.**
- Digital goods inside the iOS app use in-app purchase (App Store Review Guideline 3.1.1).
- An account-based app offers in-app account deletion (5.1.1(v)).
- Offering Google sign-in requires also offering Sign in with Apple (4.8).

#### CON-006
**Art and sound.**
- All vector art is made with VectorCraft 0.16 and all sounds with SoundCraft. Their sources are committed, so every asset can be rebuilt.
- All characters are original.

#### CON-007
**Bundle id kept.** `com.bengisu.valentinepomodoro` stays, so existing installs update in place.

### 2.5 Assumptions and dependencies

- **Apple Developer account** `Q885KHD85V` and EAS project `a0599a9f-…`. The distribution certificate expires on **7 Jan 2027**.
- **Accounts the owner creates** before the phase that needs them: Supabase (Phase 2), RevenueCat and store products (Phase 5), AdMob production ids (Phase 5), and a custom domain (now: `*.vercel.app` was unreachable from the owner's network).
- **Turkey-based owner**, so the KVKK data-protection law applies alongside the GDPR.

### 2.6 Release scope

| Release | Phase | Content | Status |
|---------|-------|---------|--------|
| v1.3.1 | — | The current App Store version | Released 2026-05-11 |
| **v1.4.0** | 1 | The design system, local re-architecture (MMKV, stores, re-render fix, Expo Router), the Classic redesign, presets, EN/TR, sounds. iOS only | Released on iOS on 2026-11-04, on build 59 |
| v1.5.0 | 2 | Accounts at pairing with Sign in with Apple, pairing by code, your partner's day, notes to your partner. iOS only ([plan](../implementations/2026-11-05-phase2-plan.md)) | Planned |
| v1.6+ | 3–6 | Shared room and presence, modes, Plus, web. The version per phase is TBD | Planned |
| v2.0.0 | 7 | Public launch under the new name and brand | Planned |
| Android | 3b | All `deferred` requirements | Deferred |

---

## 3. Specific requirements

**How to read a requirement**

- **Statement:** what the system shall do.
- **Pri:** MoSCoW priority (Must, Should, Could).
- **Target:** the phase that delivers it. "v1" means it already exists in v1.x.
- **Status:** `implemented`, `planned`, `deferred` or `dropped`.
- **Accept:** the acceptance criteria.
- **Verify:** T = automated test, D = device check, I = inspection, A = analysis. Test files are named.
- **Source:** where the requirement came from.

**Completeness rules** (so every requirement is testable without inventing detail early):
- **No Accept field?** Then the Statement is itself the acceptance criterion and must be testable as written. Implemented requirements are written that way.
- **Definition of ready:** before a phase plan is approved, every requirement it targets gets explicit **Accept** criteria and a **Verify** method in this document. Planned requirements for later phases may carry only a statement until then.
- **NFR priority:** non-functional requirements are **Must** unless marked otherwise.

| Area | Code |
|------|------|
| Timer | `TMR` |
| Notifications and reminders | `NTF` |
| Stats, goal, streak | `STA` |
| Love notes | `NTE` |
| Settings and personalisation | `SET` |
| Fly Mode | `FLY` |
| Update prompt | `UPD` |
| Ads | `ADS` |
| Storage and migration | `MIG` |
| Accounts | `ACC` |
| Pairing | `PAR` |
| Shared session and presence | `SYN` |
| Social | `SOC` |
| Modes | `MOD` |
| Monetization | `MON` |
| Web | `WEB` |
| Navigation and deep links | `NAV` |
| Onboarding | `ONB` |

NFR categories: `PERF`, `REL`, `SEC`, `PRIV`, `A11Y`, `I18N`, `UX`, `MAINT`, `PORT`.

### 3.1 External interfaces

| Interface | Direction | Purpose | Phase |
|-----------|-----------|---------|-------|
| iOS local notifications (`expo-notifications`) | out | Session end, daily reminder | v1 |
| Haptics (`expo-haptics`) | out | Feedback | v1 |
| Apple Maps (`react-native-maps`) | in/out | Fly Mode's real map | v1 |
| iTunes Lookup API | in | iOS latest-version check | v1 |
| GitHub Pages `update.json` | in | Android/other latest-version check | v1 |
| Google AdMob | in/out | Free-tier interstitials | v1 |
| Supabase (HTTPS + WSS) | in/out | Auth, data, Realtime, push triggers | 2 |
| APNs (through Expo push) | out | Shared-session and partner events | 3 |
| RevenueCat | in/out | Purchases, entitlement webhook | 5 |
| Website `/invite/[code]` + universal links | in | Pairing links | 2/6 |

### 3.2 Functional requirements

#### 3.2.1 Timer (TMR)

#### FR-TMR-001
**Statement:** The timer shall run three phases: focus, then a short break, and after every `longBreakEvery`-th completed focus a long break, then focus again.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Accept:**
- Completing focus number *n* (counting from 1) of a cycle leads to a long break when *n* = `longBreakEvery`, which resets the count to 0; otherwise it leads to a short break and the count becomes *n*.
- Completing either break leads to focus with the count unchanged.
**Verify:** T: `src/hooks/__tests__/timerPhases.test.ts` · **Source:** v1 plan §5.1

#### FR-TMR-002
**Statement:** Skipping a session shall advance the phase without counting a skipped focus toward the long break.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Accept:**
- Skip on focus leads to a short break with the count unchanged.
- Skip on a break leads to focus.
**Verify:** T: `src/hooks/__tests__/timerPhases.test.ts` · **Source:** `useTimer.ts`

#### FR-TMR-003
**Statement:** The remaining time shall always be computed from a stored end timestamp (`remaining = endAt − now`), never by decrementing a counter.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Accept:**
- After backgrounding or locking for any duration, the displayed time equals the wall-clock remainder on return, with no catch-up animation.
**Verify:** T: `src/hooks/__tests__/useSessionClock.test.ts`, `src/utils/__tests__/clockMath.test.ts`, `src/hooks/__tests__/useSlotClock.test.tsx` (the ring, since B4); D: the device backlog's Task 1 · **Source:** [ADR](../architecture/adr/README.md) (timestamp timer), DECISIONS.md #3

#### FR-TMR-004
**Statement:** The user shall be able to start, pause, resume, skip and reset a session.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Accept:**
- Pause freezes the remaining time.
- Resume continues from the frozen value.
- Reset returns to focus with the cycle count at 0.
**Verify:** T: `src/hooks/__tests__/useSessionClock.test.ts` · **Source:** v1 plan §4.1

#### FR-TMR-005
**Statement:** A session's completion shall be handled exactly once, whether it is detected by the clock's scheduler (the 1 Hz ticker before Phase 1 B4), by the app returning to the foreground, or on a cold start after the app was killed.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Known deviation:** DEF-004, reproduced and fixed in Phase 1 B3 (`e04cc8c`); see [§3.4](#34-known-deviations-as-built-found-2026-10-30).
**Accept:**
- The completion handlers run once.
- Stats are credited once.
- The slot is cleared.
- A session whose end passed while the app was killed completes once a handler for its kind has subscribed, however late the screen mounts; until then it waits, and nothing ticks.
**Verify:** T: `src/hooks/__tests__/useSessionClock.test.ts` (foreground+ticker race, cold start), `src/stores/__tests__/coldStartCompletion.test.tsx` (late subscriber, waiting, kind), `src/stores/__tests__/clockStore.test.tsx` (completion once at $r \le 0$, since B4); D: [B3 §6.3](../implementations/2026-10-30-phase1-b3-zustand-stores.md), a Focus session and a flight that ended while the app was killed, each credited once on relaunch (passed on `v1.4.0-tf.44`, 2026-10-30) · **Source:** v1 README "Idempotency"; [timer unification](../implementations/2026-04-19-timer-unification.md)

#### FR-TMR-006
**Statement:** The visible timer text shall update every second while a session runs, on the Classic screen and on the Fly screen.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Accept:**
- Under fake timers, the text goes 25:00 → 24:59 → 24:00.
- This must keep passing through the Phase 1 re-render refactor (it did through B4, 2026-10-30, and was mutation-checked again).
- Since B4: the text changes at most ε (4 ms) plus timer latency after the displayed second changes, once per displayed second, never twice, and not at all while paused ([Phase 1 plan §4.2](../implementations/2026-10-29-phase1-plan.md#42-when-the-clock-store-emits-b4), corrected in B4).
**Verify:** T: `src/context/__tests__/timerTextTicks.test.tsx`, `src/screens/__tests__/timerScreenTicks.test.tsx`, `src/stores/__tests__/clockStore.test.tsx`, `src/utils/__tests__/clockMath.test.ts`, `src/components/__tests__/TimerText.test.tsx`; D: [B4 §6.3](../implementations/2026-10-30-phase1-b4-rerender-refactor.md#63-device-iphone-testflight-build-45-passed) · **Source:** PLAN-REHAUL §4.5

#### FR-TMR-007
**Statement:** The minutes credited for a session shall be the duration captured when the session started, not the setting at completion.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Accept:**
- Changing the focus length mid-session doesn't change the credited minutes.
**Verify:** D: the [Phase 4 test guide, Test F](../archive/PHASE4_TEST.md) · **Source:** DECISIONS.md #5

#### FR-TMR-008
**Statement:** A paused Pomodoro session shall be preserved unchanged while a Fly session runs, and the reverse.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Accept:**
- Pause Pomodoro at 15:00, then run and finish a Fly session: Pomodoro still shows 15:00 paused, and Resume works.
**Verify:** T: `src/hooks/__tests__/useSessionClock.test.ts` (two-slot) · **Source:** timer unification. **Superseded in v2** by [FR-SYN-001](#fr-syn-001): one engine, with modes as skins.

#### FR-TMR-009
**Statement:** Focus, short-break and long-break lengths and `longBreakEvery` shall be configurable within limits.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Accept:**
- Focus: 1–180 min.
- Short break: 1–60 min.
- Long break: 1–120 min.
- `longBreakEvery`: 2–10.
- Out-of-range input is rejected and the old value kept.
**Verify:** I: `SettingsScreen.tsx` validation · **Source:** code

#### FR-TMR-010
**Statement:** The user shall be able to pick a session preset on Classic: 25/5, 50/10 or 90/20, or Custom, which uses the durations set in Settings.
**Pri:** Should · **Target:** Phase 1 (D1) · **Status:** implemented
**Accept:**
- Choosing a preset sets the focus, short-break and long-break lengths (25/5/15, 50/10/30, 90/20/20).
- Choosing Custom applies the durations typed in Settings, which no preset overwrites; editing one in Settings selects Custom.
**Verify:** T: `src/constants/__tests__/presets.test.tsx`, `src/screens/__tests__/classic.test.tsx`, `src/screens/__tests__/settingsKeyboard.test.tsx` · **Source:** the owner, 2026-10-30 (build 48 device check)

#### FR-TMR-011
**Statement:** While a session runs and the app is in the foreground, the screen shall not dim or lock by itself, in Classic (either layout) and in Fly, on every tab.
**Pri:** Must · **Target:** 1.5.1 · **Status:** implemented (1.5.1; its TestFlight device check is pending)
**Known deviation:** DEF-010, fixed in 1.5.1; see [§3.4](#34-known-deviations-as-built-found-2026-10-30).
**Accept:**
- A running focus, break or flight keeps the screen on, whatever Auto-Lock is set to and with Low Power Mode on.
- A paused, stopped or finished session lets the screen lock again at the Auto-Lock interval.
- An ended session that waits for its handler (DEF-004) doesn't keep the screen on.
- The side button still locks the phone, and the session keeps running.
- No background mode is added for this (DEF-009).
- **On a Mac (since 1.5.2):** a running session also keeps the Mac's display from sleeping, through `modules/mac-display-awake`. A Mac is reported to ignore the idle timer for an iPad app. On an iPhone or iPad that module does nothing.
**Verify:** T: `src/hooks/__tests__/useKeepScreenAwake.test.tsx` (since 1.5.2, the Mac calls too); D: a TestFlight build with Auto-Lock at 30 s, never a dev build, which keeps the screen on by itself ([the fix §6](../implementations/2026-11-12-v151-screen-sleep-fix.md)); D: on a Mac, with the display set to sleep after 1 minute ([1.5.2's Mac record](../implementations/2026-11-15-v152-mac.md)) · **Source:** the owner's report, 2026-11-12; [the audit](../implementations/2026-11-12-screen-sleep-audit.md)

#### 3.2.2 Notifications and reminders (NTF)

#### FR-NTF-001
**Statement:** When notifications are on, starting or resuming a session shall schedule one local notification for its end, and pause, skip, reset or a mode switch shall cancel that one notification only.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Accept:**
- A paused session never fires a notification, including one whose scheduling took over 1 s (DEF-005, fixed in Phase 2 A4).
- Other scheduled notifications (the daily reminder) survive.
- On Android, the end notification is an exact alarm, so it isn't deferred (DEF-012, Android build 1).
**Known deviation:** DEF-012, Android only, fixed for Android build 1; see [§3.4](#34-known-deviations-as-built-found-2026-10-30).
**Verify:** T: `src/hooks/__tests__/lateNotificationId.test.tsx`; T: the exact-alarm permissions, `src/constants/__tests__/appConfig.test.ts`; D: [Phase 4 test guide](../archive/PHASE4_TEST.md) Tests A–C; D: `dumpsys alarm` on the Android emulator ([Android build 1 record](../implementations/2026-11-25-android-build1.md)) · **Source:** DECISIONS.md #4

#### FR-NTF-002
**Statement:** The user shall be able to enable a daily reminder at a chosen time with quiet hours. A reminder time inside the quiet hours moves to the quiet-hours end.
**Pri:** Should · **Target:** v1 · **Status:** implemented
**Accept:**
- The defaults are 19:00 with quiet hours 22:00–08:00.
- Quiet hours that cross midnight are handled.
- Notification permission is asked only when the user enables reminders.
- On Android, each time row shows its time and opens the system's time dialog only when it's tapped (DEF-013).
**Known deviation:** DEF-013, Android only, fixed for Android build 1; see [§3.4](#34-known-deviations-as-built-found-2026-10-30).
**Verify:** I: `src/utils/notifications.ts`; T: the Android time row, `src/components/settings/__tests__/timeRowAndroid.test.tsx` · **Source:** code

#### FR-NTF-003
**Statement:** Tapping a notification shall open the Timer tab.
**Pri:** Should · **Target:** v1 · **Status:** implemented · **Verify:** T: `src/__tests__/router.test.tsx` (since B6); D: [B6 §6.6](../implementations/2026-10-30-phase1-b6-expo-router.md), item 7

#### FR-NTF-004
**Statement:** In a shared session, the session-end alert and the partner's pause, resume and skip events shall reach both phones as server pushes, so a sleeping phone never shows a stale local alert.
**Pri:** Must · **Target:** Phase 3 · **Status:** planned
**Accept:**
- A partner pauses while my phone is locked: I get the pause push and no session-end alert at the old time.
**Verify:** D (two physical phones) · **Source:** PLAN-REHAUL §4.2

#### 3.2.3 Stats, goal and streak (STA)

#### FR-STA-001
**Statement:** Completed focus sessions shall be counted per day (sessions and minutes), attributed to the day the session **started**.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Known deviation:** DEF-001, fixed in Phase 1 B3 (`7863e50`); see [§3.4](#34-known-deviations-as-built-found-2026-10-30).
**Accept:**
- A session started at 23:50 and finished at 00:15 counts toward the earlier day.
**Verify:** I: `useTimer.ts` uses `getDayKeyFromDate(sessionStartedAt)`; T: `src/screens/__tests__/flyCredit.test.tsx` (Fly) · **Source:** code

#### FR-STA-002
**Statement:** A session's credit shall be applied at most once, even if its completion is replayed.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Known deviation:** DEF-001, DEF-002, both fixed in Phase 1 B3 (`7863e50`, `71d836f`); see [§3.4](#34-known-deviations-as-built-found-2026-10-30).
**Accept:**
- `lastAppliedSessionId` blocks a second credit for the same `sessionId`, also after a relaunch.
**Verify:** T: `src/stores/__tests__/statsCredit.test.tsx`, `src/screens/__tests__/flyCredit.test.tsx` · **Source:** code

#### FR-STA-003
**Statement:** The Stats screen shall show today, the all-time totals and the last seven days, each day with its sessions and minutes, switchable between a sessions view and a minutes view, under one summary line of the week.
**Pri:** Must · **Target:** v1 · **Status:** implemented · **Verify:** D

#### FR-STA-004
**Statement:** The user shall be able to set a daily focus goal (presets 25, 50, 75 or 100, or custom 0–1440 min, where 0 means off; the default is 50). Reaching it shall show a celebration once per day.
**Pri:** Should · **Target:** v1 · **Status:** implemented · **Verify:** I: `useStats.ts` clamp; D

#### FR-STA-005
**Statement:** The streak shall count consecutive goal-hit days; a gap of 2 or more days since the last hit resets the current streak, and the best streak is kept.
**Pri:** Should · **Target:** v1 · **Status:** implemented · **Verify:** I: `normalizeStreakForToday`; T: `src/stores/__tests__/statsCredit.test.tsx`
**Known deviation:** DEF-003, fixed in Phase 1 B3 (`7863e50`); see [§3.4](#34-known-deviations-as-built-found-2026-10-30).

#### FR-STA-006
**Statement:** The Stats screen shall never crash when stats finish loading while it is mounted.
**Pri:** Must · **Target:** Phase 0 · **Status:** implemented
**Verify:** T: `src/screens/__tests__/StatsScreen.hooks.test.tsx` · **Source:** [Phase 0](../implementations/2026-10-29-phase0-foundation.md#33-the-stats-screen-fix)

#### FR-STA-007
**Statement:** The couple streak shall count a day as a hit when the couple's combined credited minutes reach the couple goal, in the couple's `home_tz`. One missed day per ISO week is covered automatically by a freeze.
**Pri:** Should · **Target:** Phase 3 · **Status:** planned · **Verify:** T · **Source:** PLAN-REHAUL §8.6

#### FR-STA-008
**Statement:** Plus users shall see their full history (monthly and yearly) and be able to export it as CSV.
**Pri:** Could · **Target:** Phase 5 · **Status:** planned · **Source:** PLAN-REHAUL §3.4

#### 3.2.4 Love notes (NTE)

#### FR-NTE-001
**Statement:** The user shall be able to add, edit and delete love notes. After a completed focus session (when enabled), a random note shall be shown, never the same note twice in a row when more than one exists.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Known deviation:** DEF-011, fixed in 1.5.2; see [§3.4](#34-known-deviations-as-built-found-2026-10-30).
**Accept:**
- With zero notes, a fallback note is shown.
- One note per completed focus: closing it opens no second sheet, yours or your partner's (since 1.5.2).
**Verify:** I: `useLoveNotes.ts` `pickRandomNote`; T: the note after a completed focus, and after a goal celebration, `src/screens/__tests__/timerScreenOverlays.test.tsx` (Phase 1 B5); T: one sheet per completion on the real navigator, `src/__tests__/router.test.tsx` (1.5.2, DEF-011) · **Source:** v1 plan §4.4

#### FR-NTE-002
**Statement:** Fresh installs shall get name-free default notes. Existing installs keep their notes, including the Bengisu-era defaults when the user never edited them.
**Pri:** Must · **Target:** Phase 1 (B2, D2) · **Status:** implemented (D2: 20 name-free defaults per language, `defaults.ts`; existing installs keep theirs)
**Verify:** T: `src/screens/__tests__/notes.test.tsx` (the defaults), `src/utils/__tests__/storageMigration.test.ts` (B2's migration over the `v131` fixtures); D: the device checks through TestFlight build 58 · **Source:** PLAN-PHASE1 §0, B2

#### FR-NTE-003
**Statement:** Notes written by a partner shall be delivered to the other partner and shown after **their** focus sessions.
**Pri:** Must · **Target:** Phase 2, delivered when the partner's app next refreshes; pushes wait for Phase 3 · **Status:** planned · **Verify:** T; D (two physical phones) · **Source:** PLAN-REHAUL §3.5 #1; the owner, 2026-11-05 ("Add it to 1.5.0")

#### 3.2.5 Settings and personalisation (SET)

#### FR-SET-001
**Statement:** The settings shall persist across restarts: durations, notifications, sound, haptics, love notes on or off, theme mode (system, light or dark), background animations, the Fly ambient sound, the Timer's preset and Custom's durations (`presetChoice`, `customDurations`; optional, derived from `durations` when absent), and the app's language (System, English or Türkçe; under its own key, `language_choice`, outside the settings blob; applied at the next launch).
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Known deviation:** DEF-007 (the haptics half fixed in Phase 1 B3, `ca21ef0`; the sound half fixed in D4: the Sound switch plays and silences the three UI sounds, `0e70b1a`) and DEF-008 (fixed 2026-10-30, reopened by the build 48 device check and fixed again in `cec4319`, then closed in D2 by the number wheel); see [§3.4](#34-known-deviations-as-built-found-2026-10-30).
**Accept:**
- The defaults are those in `src/constants/defaults.ts`.
- New fields merge into saved settings without loss.
**Verify:** T: `src/__fixtures__/storage/__tests__/v131.test.tsx` (shapes); T: `src/screens/__tests__/settingsKeyboard.test.tsx` (no number opens a keyboard: Settings sets them on the system wheel, DEF-008) · **Source:** code

#### FR-SET-002
**Statement:** The app shall offer the Strawberry Milk (light) and Midnight Plum (dark) themes, generated from tokens whose text and background pairs meet the contrast floor ([NFR-A11Y-001](#nfr-a11y-001)).
**Pri:** Must · **Target:** Phase 1 (C1, D1) · **Status:** implemented (D1, `46a5b00`: `useTheme` returns Strawberry Milk or Midnight Plum from `palette.ts`. Light and dark follow the system appearance; v1's in-app switch is retired (D2, the owner).)
**Verify:** T: `src/theme/__tests__/contrast.test.ts`, `src/__tests__/router.test.tsx`; D: the D1 device check, and the device checks through TestFlight build 58 · **Source:** DESIGN.md, PLAN-PHASE1 C1

#### FR-SET-003
**Statement:** Plus shall unlock further themes: Matcha Latte, Peach Soda and the seasonal themes.
**Pri:** Could · **Target:** Phase 5 · **Status:** planned · **Source:** PLAN-REHAUL §3.5

#### FR-SET-004
**Statement:** Focus start, break start and completion shall play short sounds (each ≤ 1.5 s and ≤ 25 KB), which respect the silent switch and a Settings toggle.
**Pri:** Should · **Target:** Phase 1 (D4) · **Status:** implemented (D4 made the three sounds, approved by the owner on 2026-10-30; the D4 wiring plays them in Classic, `0e70b1a`. The device check passed on TestFlight builds 56 and 58: the silent switch, the music mix and the Sound switch.)
**Verify:** T: `src/audio/__tests__/uiSounds.test.ts`, `src/screens/__tests__/classic.test.tsx` ("Classic's sounds"); D: the device check on builds 56 and 58 (the silent switch, the music mix and the Sound switch) · **Source:** PLAN-PHASE1 D4; closes DECISIONS.md Q1

#### FR-SET-005
**Statement:** The app shall be available in English and Turkish, following the device language unless the person chooses English or Türkçe in Settings, which applies the next time the app opens, with the UI copy reviewed in both.
**Pri:** Must · **Target:** Phase 1 (D3) · **Status:** implemented (D3: every string in English and Turkish, the copy review applied; the device check passed on TestFlight build 56 at the default text size and on build 58 at the largest)
**Verify:** T: `src/i18n/__tests__/i18n.test.ts`, `src/__tests__/noRawText.test.ts`, `src/screens/__tests__/settings.test.tsx` (the Language row); D: the D3 device check, builds 56 and 58 · **Source:** PLAN-PHASE1 D3; the owner, 2026-10-31 (the in-app choice) and 2026-11-01 (applied at the next launch)

#### 3.2.6 Fly Mode (FLY)

#### FR-FLY-001
**Statement:** In Fly Mode the user shall pick an origin and destination airport. The session length shall be derived from the great-circle distance as (distance / 900 km/h + band overhead) / 5, clamped to 5–180 min. In practice the minimum is 9 min.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Verify:** T: `src/utils/__tests__/geoMath.equivalence.test.ts` (`flightDurationToSeconds`) · **Source:** `geoMath.ts`

#### FR-FLY-002
**Statement:** The plane shall move along the great-circle path in step with the clock, including across the ±180° meridian. The UI-thread worklet and the JS interpolation shall agree to 1e-9.
**Pri:** Must · **Target:** v1 · **Status:** implemented
**Verify:** T: `src/utils/__tests__/geoMath.equivalence.test.ts` · **Source:** [plane clock-driven](../implementations/2026-04-20-plane-clock-driven.md)

#### FR-FLY-003
**Statement:** Fly Mode shall be offered only where it works: iOS today. A stored Fly mode on a platform without it shall open Classic.
**Pri:** Must · **Target:** Phase 0 · **Status:** implemented
**Verify:** T: `src/constants/__tests__/features.test.ts`, `src/context/__tests__/flyModeGuard.test.tsx` · **Source:** [android-hide-fly-mode](../implementations/2026-10-29-android-hide-fly-mode.md)

#### FR-FLY-004
**Statement:** Fly Mode code, the map library and the airport data shall load only when Fly is first opened.
**Pri:** Should · **Target:** Phase 1 (B1, B1b) · **Status:** implemented (B1 `5b10a78`, B1b `0d63145`; device check passed on `v1.4.0-tf.43`, 2026-10-30)
**Verify:** T: `src/screens/__tests__/flyLazyLoad.test.tsx`, `src/utils/__tests__/airportAsset.test.ts`, `src/utils/__tests__/airportData.test.ts` · **Source:** [B1 doc](../implementations/2026-10-29-phase1-b1-lazy-fly-mode.md), [B1b doc](../implementations/2026-10-29-phase1-b1b-airports-asset.md)

#### FR-FLY-005
**Statement:** Fly Together shall show both partners' planes on one original illustrated world map, on every platform, with passport stamps on landing.
**Pri:** Must · **Target:** Phase 4b · **Status:** planned · **Source:** PLAN-REHAUL §4.8

#### FR-FLY-006
**Statement:** Before take-off, each partner shall tear a boarding pass, with a press-and-hold accessible alternative. The flight departs when both have torn it or after a 10 s grace. The animation can be turned off.
**Pri:** Could · **Target:** Phase 4b · **Status:** planned · **Source:** [ticket-cutting proposal](../proposals/ticket-cutting-feature.md), PLAN-REHAUL §2.5

#### FR-FLY-007
**Statement:** Plus users on phones shall be able to switch Fly Together to the real map.
**Pri:** Could · **Target:** Phase 4c · **Status:** planned (Android: deferred) · **Source:** PLAN-REHAUL §0

#### 3.2.7 Update prompt (UPD)

#### FR-UPD-001
**Statement:** After the first frame of a cold launch, and on returning to the app when the last answer is at least 6 hours old and no session is running, the app shall check for a newer store version: iTunes Lookup on iOS, `update.json` elsewhere. The iOS lookup URL shall change at least hourly, and on every check the user asks for, because Apple's CDN and the phone's URL cache keep an exact URL for up to 24 hours. When the store version is newer, each check shall show a dismissible prompt.
**Pri:** Should · **Target:** v1 · **Status:** implemented · **Verify:** I: `useUpdateCheck.ts`; T: `src/hooks/__tests__/useUpdateCheck.test.tsx`, `src/utils/__tests__/semver.test.ts` (since Phase 1 B7 the launch check runs after the first frame; the forced check runs at once) · **Source:** [update check](../implementations/2026-04-17-app-store-update-check.md), [audit](../implementations/2026-11-06-update-check-audit.md), [1.4.2](../implementations/2026-11-06-v142-update-check-fix.md). The earlier "at most once per version" went: the code has prompted at every check since 1.3.1, the owner's rule of 2026-04-17.

#### 3.2.8 Ads (ADS)

#### FR-ADS-001
**Statement:** Free users shall see an interstitial after a completed session only when **all** of these hold:
- at least 2 sessions have completed since the last ad
- at least 120 s have passed since it
- no love note or goal celebration is showing
- (v2) the user is not on Plus, is on a native platform, has no running shared session, and has resolved consent

**Pri:** Must · **Target:** v1 (rules 1–3), Phase 5 (rule 4) · **Status:** implemented / planned
**Known deviation:** DEF-006; DEF-011, fixed in 1.5.2; see [§3.4](#34-known-deviations-as-built-found-2026-10-30).
**Accept (since 1.5.2):** the interstitial is asked for only once the Timer has been calm for `INTERSTITIAL_SETTLE_MS` (in front, idle, no note or celebration due), so a sheet that has just closed has finished leaving; an ad that fails to show isn't counted as shown, and the next one loads at once.
**Verify:** I: `src/ads/AdPolicy.ts`; T: rule 3 on Classic, `src/screens/__tests__/timerScreenOverlays.test.tsx` (Phase 1 B5); T: `src/ads/__tests__/adReadiness.test.ts` (the interstitial is loaded by the 2nd completed session after B7's deferred start; since 1.5.2, a failed show); T: the wait after a closed sheet on the real navigator, `src/__tests__/router.test.tsx` (1.5.2); D: the ad after a note closed with Close, on a TestFlight build (1.5.2); T (Phase 5) · **Source:** PLAN-REHAUL §8.7

#### FR-ADS-002
**Statement:** No ad request shall be made before Google UMP consent is resolved in the EEA, the UK and Switzerland. Non-personalised ads shall be served when consent is declined.
**Pri:** Must · **Target:** Phase 5 · **Status:** planned · **Source:** PLAN-REHAUL §4.6. Prior work exists in tag `archive/ios-ads-consent-1.2.3`.

#### FR-ADS-003
**Statement:** On a Mac (the iPad app on Apple silicon), the app shall show one always-on banner at the bottom of the window, on every tab, with the screens laid out above it. Stats shall show no banner of its own there. The interstitial shall follow FR-ADS-001 as on an iPhone.
**Pri:** Should · **Target:** 1.5.2 · **Status:** implemented (1.5.2; untested on a Mac)
**Accept:**
- Only on a Mac: no iPhone or iPad screen changes.
- The banner is as wide as the window, and after a resize it takes the new width about a second after the resize ends.
- With no ad, it takes no space.
- It asks for non-personalised ads only, once the ads SDK has started.
**Verify:** T: `src/ads/__tests__/macBanner.test.tsx`; T: `src/__tests__/macRouter.test.tsx` (exactly one banner on every tab, on the real navigator); T: `src/platform/__tests__/isMac.test.ts`; D: on a Mac, from TestFlight ([the record §6.2](../implementations/2026-11-15-v152-mac.md)) · **Source:** the owner, 2026-11-15 ("for macs only we should have always a ad banner at the bottom", and "Both"); [the Mac audit §9](../implementations/2026-11-13-mac-version-audit.md)

#### 3.2.9 Storage and migration (MIG)

#### FR-MIG-001
**Statement:** Updating from any released version to a later one shall preserve every stored value: stats, notes, settings, reminder, clock and ad-policy state.
**Pri:** Must · **Target:** every release · **Status:** implemented (1.3.1 → 1.4.0 TestFlight passed A0); re-verified each release
**Verify:**
- T: `src/__fixtures__/storage/__tests__/v131.test.tsx`, plus the B2 migration tests
- D: E1 (a TestFlight build over App Store 1.3.1)

**Source:** PLAN-PHASE1 A3, B2, E1

#### FR-MIG-002
**Statement:** The one-time AsyncStorage → MMKV migration shall:
- copy every key
- write its done-flag last
- be safe to re-run after a crash at any point
- copy corrupt values as they are

AsyncStorage stays untouched for one release as a fallback.
**Pri:** Must · **Target:** Phase 1 (B2) · **Status:** implemented (`dd1e894`; device check passed on `v1.4.0-tf.43`, 2026-10-30) · **Verify:** T: `src/utils/__tests__/storageMigration.test.ts`, `src/utils/__tests__/storage.test.ts` over every A3 fixture · **Source:** PLAN-PHASE1 B2, [B2 doc](../implementations/2026-10-29-phase1-b2-mmkv-migration.md)

#### FR-MIG-003
**Statement:** When a feature first needs them, local stats history and notes shall be uploaded once, guarded by an idempotency key.
**Pri:** Must · **Target:** Phase 3 · **Status:** planned · **Source:** PLAN-REHAUL §7 Phase 2; the owner, 2026-11-05 ("Wait for 1.6.0")

#### 3.2.10 Accounts (ACC)

#### FR-ACC-001
**Statement:** The timer, stats, notes and Classic shall work fully without an account. An account is needed only to pair.
**Pri:** Must · **Target:** Phase 2 · **Status:** planned · **Source:** PLAN-REHAUL §3.2

#### FR-ACC-002
**Statement:** Users shall create an account only when they choose to pair, with Sign in with Apple. Email and Google wait for Android or web. A solo user has no account, and sends nothing to the server except the anonymous start-up report ([NFR-PERF-008](#nfr-perf-008)).
**Pri:** Must · **Target:** Phase 2 · **Status:** planned · **Source:** the owner, 2026-11-05 ([Phase 2 plan](../implementations/2026-11-05-phase2-plan.md) §0.1 and §0.3; it replaces anonymous sign-in, PLAN-REHAUL §4.1)

#### FR-ACC-003
**Statement:** Users shall be able to delete their account inside the app. Deletion cascades through their data and dissolves the couple; the partner keeps their own history.
**Pri:** Must · **Target:** Phase 2 · **Status:** planned · **Source:** CON-005; PLAN-REHAUL §4.3

#### FR-ACC-004
**Statement:** Users shall be able to download all their data as JSON.
**Pri:** Must · **Target:** Phase 2 · **Status:** planned · **Source:** GDPR, KVKK

#### 3.2.11 Pairing (PAR)

#### FR-PAR-001
**Statement:** A user shall be able to invite a partner with a 6-character code (no look-alike characters) that expires and can be used once, shared as text. From Phase 6, a link shall also work: opening it shall open the app if installed, otherwise the store or the web app.
**Pri:** Must · **Target:** Phase 2 (the code), Phase 6 (the link) · **Status:** planned · **Source:** PLAN-REHAUL §4.3, §4.7; the owner, 2026-11-05 ("Codes only for now")

#### FR-PAR-002
**Statement:** A user shall belong to at most one couple at a time, and either partner shall be able to unpair.
**Pri:** Must · **Target:** Phase 2 · **Status:** planned · **Source:** schema `couple_members unique (user_id)`

#### FR-PAR-003
**Statement:** A paired user shall see their partner's name and today's stickers, minutes and goal, read-only, refreshed when the app comes to the foreground. A solo user sends none of this to the server.
**Pri:** Must · **Target:** Phase 2 · **Status:** planned · **Verify:** T: `src/server/__tests__/home.test.ts`, `src/server/__tests__/dayReports.test.ts`, `src/server/__tests__/soloLaunch.test.tsx`; D (two physical phones) · **Source:** the owner, 2026-11-05 ([Phase 2 plan](../implementations/2026-11-05-phase2-plan.md) §0.1)

#### 3.2.12 Shared session and presence (SYN)

#### FR-SYN-001
**Statement:** All modes shall run on one session engine. A mode adds visuals and a reward model, never its own clock.
**Pri:** Must · **Target:** Phase 3 · **Status:** planned · **Source:** PLAN-REHAUL §3.3

#### FR-SYN-002
**Statement:** Either partner shall be able to start a shared session, and both phones shall show the same clock. Pause, resume and skip by either partner shall apply to both.
**Pri:** Must · **Target:** Phase 3 · **Status:** planned
**Accept:**
- The displayed remaining time on two phones differs by ≤ 250 ms ([NFR-PERF-006](#nfr-perf-006)).
**Verify:** D (two phones) · **Source:** PLAN-REHAUL §0, §4.2

#### FR-SYN-003
**Statement:** The server shall own session time: commands carry no client timestamps, every command is idempotent, and concurrent commands resolve by optimistic concurrency without an error to the user.
**Pri:** Must · **Target:** Phase 3 · **Status:** planned · **Verify:** T (pgTAP + client) · **Source:** PLAN-REHAUL §4.2, §8.2

#### FR-SYN-004
**Statement:** Each partner shall be credited for the focus time they were present, once per session.
**Pri:** Must · **Target:** Phase 3 · **Status:** planned · **Source:** PLAN-REHAUL §8.3

#### FR-SYN-005
**Statement:** Commands made offline shall be queued and replayed on reconnect. If the server state moved on, it wins, and the UI explains what happened.
**Pri:** Must · **Target:** Phase 3 · **Status:** planned · **Source:** PLAN-REHAUL §4.2

#### FR-SYN-006
**Statement:** Each partner shall see the other's presence (focusing, break, idle or away), their intention and their local time.
**Pri:** Must · **Target:** Phase 3 · **Status:** planned · **Source:** PLAN-REHAUL §3.2, §3.5 #5–6

#### 3.2.13 Social (SOC)

#### FR-SOC-001
**Statement:** A partner shall be able to send a cheer, at most 1 per 5 minutes.
**Pri:** Should · **Target:** Phase 3 · **Status:** planned · **Source:** PLAN-REHAUL §3.5 #2

#### FR-SOC-002
**Statement:** The couple shall get a weekly recap card that can be shared to Stories.
**Pri:** Could · **Target:** Phase 4+ · **Status:** planned · **Source:** PLAN-REHAUL §3.5 #7

#### FR-SOC-003
**Statement:** Milestones (for example, the first 10 hours together) shall unlock with a celebration.
**Pri:** Could · **Target:** Phase 4+ · **Status:** planned

#### 3.2.14 Modes (MOD)

#### FR-MOD-001
**Statement:** Classic (free) shall be the redesigned timer, with Pomo & Doro reacting to phases and one sticker-placement moment on completion.
**Pri:** Must · **Target:** Phase 1 (D1) · **Status:** planned · **Source:** PLAN-PHASE1 D1, DESIGN.md

#### FR-MOD-002
**Statement:** Shared Garden (free) shall grow plants from growth points. Its growth formula, with a 1.5× together bonus and geometric stage thresholds, is in PLAN-REHAUL §8.5. There is **no decay**: missed days only show a sleepy pose.
**Pri:** Must · **Target:** Phase 4a · **Status:** planned

#### FR-MOD-003
**Statement:** The Study-date Room (Plus) shall unlock furniture and decor from focus minutes.
**Pri:** Should · **Target:** Phase 4d · **Status:** planned

#### FR-MOD-004
**Statement:** The Shared Pet (Plus) shall grow and gain happiness and tricks from joint focus, with no neglect penalties.
**Pri:** Should · **Target:** Phase 4e · **Status:** planned

#### 3.2.15 Monetization (MON)

#### FR-MON-001
**Statement:** One Plus purchase shall unlock Plus for both partners. The entitlement belongs to the buyer and follows them across unpairing and re-pairing.
**Pri:** Must · **Target:** Phase 5 · **Status:** planned · **Source:** PLAN-REHAUL §4.6

#### FR-MON-002
**Statement:** The Free tier shall include:
- Classic and the Shared Garden
- pairing, the shared room and presence
- cheers and partner notes
- 2 themes and 7-day stats
- capped ads

Plus adds Fly Together, the Study-date Room and the Shared Pet, all themes, full history, widgets and no ads.
**Pri:** Must · **Target:** Phase 5 · **Status:** planned · **Source:** PLAN-REHAUL §3.4

#### FR-MON-003
**Statement:** The paywall shall never appear before the user's first completed session, nor over a running session.
**Pri:** Must · **Target:** Phase 5 · **Status:** planned

#### FR-MON-004
**Statement:** Refunds and expiries shall revoke Plus through the webhook, and purchases shall be restorable.
**Pri:** Must · **Target:** Phase 5 · **Status:** planned

#### FR-MON-005
**Statement:** Purchases shall work on iOS (in-app purchase), on the web (Stripe through RevenueCat Web Billing), and on Android when it returns.
**Pri:** Must · **Target:** Phase 5–6 · **Status:** planned

#### FR-MON-006
**Statement:** A user shall be able to gift Plus to their partner, with a custom reveal screen (the heritage of today's gift screen).
**Pri:** Could · **Target:** Phase 5 · **Status:** planned · **Source:** PLAN-REHAUL §3.5 #12

#### 3.2.16 Web (WEB)

#### FR-WEB-001
**Statement:** The app shall run as a web app at `app.<domain>`, with no ads, in-tab and Web Push notifications, and haptics doing nothing.
**Pri:** Must · **Target:** Phase 6 · **Status:** planned · **Source:** PLAN-REHAUL §4.7

#### FR-WEB-002
**Statement:** The marketing site shall serve:
- `/invite/[code]`
- `/.well-known/apple-app-site-association` and `assetlinks.json`
- the privacy policy and terms in EN and TR

**Pri:** Must · **Target:** Phase 2 (the privacy policy), Phase 6 (`/invite/[code]` and the `.well-known` files) · **Status:** planned

#### 3.2.17 Navigation (NAV)

#### FR-NAV-001
**Statement:** A `valentinepomodoro://` link shall open its tab: `valentinepomodoro://` Timer, `valentinepomodoro://stats` Stats, `valentinepomodoro://settings` Settings and `valentinepomodoro://notes` Notes, whether the link launches the app or arrives while it runs. Any other path shall open a not-found screen with a link to Timer.
**Pri:** Should · **Target:** Phase 1 (B6) · **Status:** implemented (B6, `a736b22`, merged as `1b7a8d7`; the deep links passed on TestFlight build 46, `v1.4.0-tf.46`, 2026-10-30; the fix for its tab flicker, merged as `63f1db2`, passed on build 47, `v1.4.0-tf.47`)
**Verify:** T: `src/__tests__/router.test.tsx` (each URL cold and warm, through the router's own URL parsing); D: [B6 §6.6](../implementations/2026-10-30-phase1-b6-expo-router.md), item 6 · **Source:** PLAN-PHASE1 B6, [ADR-0028](../architecture/adr/0028-expo-router.md)

#### 3.2.18 Onboarding (ONB)

#### FR-ONB-001
**Statement:** On a new install's first launch, the app shall offer a guided tutorial in which Pomo & Doro take turns explaining the app in speech bubbles, with their own non-human babble voices; it can be skipped at any step and replayed later.
**Pri:** Must · **Target:** Phase 1 (D5) · **Status:** implemented (D5, 2026-11-01; the device check passed on TestFlight build 58, `v1.4.0-tf.58`)
**Known deviation:** DEF-014, Android only and cosmetic, open; DEF-015, Android only, intermittent, open; see [§3.4](#34-known-deviations-as-built-found-2026-10-30).
**Verify:** T: `src/screens/tutorial/__tests__/tourFlow.test.tsx`, `src/screens/tutorial/__tests__/tutorialModel.test.ts`, `src/screens/tutorial/__tests__/tourStoreAndPlacement.test.ts`, `src/screens/tutorial/__tests__/tourWorstCase.test.tsx`; D: the build 58 device check · **Source:** the owner, 2026-11-01; [D5 record](../implementations/2026-11-01-phase1-d5-tutorial.md)

#### FR-ONB-002
**Statement:** On the first launch after an update, the app shall show existing users a short tutorial of that version's new features, once; a new install sees the general tutorial (FR-ONB-001) instead. v1.4, the first version with any onboarding, shows its updaters the general tutorial.
**Pri:** Must · **Target:** every version that adds features, from Phase 1 (D5) · **Status:** implemented for v1.4 (updaters from 1.3.1 see the general tutorial once: `dueTutorial` in `src/screens/tutorial/tutorials.ts` returns it when no tutorial has been seen). Every later version that adds features must add its own version tutorial to that list.
**Verify:** T: `src/screens/tutorial/__tests__/tutorialModel.test.ts` (`dueTutorial`), `src/screens/tutorial/__tests__/tourStoreAndPlacement.test.ts`; D: the build 58 device check · **Source:** the owner, 2026-11-01; [D5 record](../implementations/2026-11-01-phase1-d5-tutorial.md)

### 3.3 Non-functional requirements

#### NFR-PERF-001
**Statement:** Cold-start time-to-interactive shall be ≤ 1.0 s on an iPhone 12-class device.
**Target:** Phase 1 E3 · **Status:** implemented (accepted by the owner on 1.5.0's build 64, 2026-11-07, "Accept it as met": a median of 80 ms over 40 clean starts on an iPhone 16, and 110 ms over 3 on an iPhone 14 on build 63, with no iPhone 12-class phone measured ([F3 record](../implementations/2026-11-07-phase2-f3-measures.md)). There's no baseline from 1.4.x: the B7 probe ran on TestFlight builds 46 and 47, 2026-10-30, and its numbers were never recorded, and the owner chose field collection over hand-timed runs, 2026-11-05 ([A1 record §3.3](../implementations/2026-11-05-phase2-a0-a1-baselines-budget.md))) · **Verify:** D: the B7 start-up probe on a TestFlight build. TTI is the first idle moment after the root's first layout, in ms from the JS bundle's start (`executeJavaScriptBundleEntryPointStart`), the median of ≥ 12 clean cold starts; the owner set this reading of the 1.0 s target on 2026-10-30. The B7 before/after comparison uses the same moment measured from the probe's own start, which needs no native marker ([B7 record §4](../implementations/2026-10-30-phase1-b7-deferred-startup.md#4-mathematical--statistical-details)). The native time before the bundle starts isn't measured (no Mac for Instruments). T: `src/startup/__tests__/deferredStartup.test.ts`, `src/startup/__tests__/probeStats.test.ts`, `src/startup/__tests__/StartupDiagnostics.test.tsx` · **Source:** PLAN-REHAUL §6.2, PLAN-PHASE1 B7

#### NFR-PERF-002
**Statement:** The startup JavaScript (Hermes bytecode) of 1.5.0 shall be no larger than 4,640,000 B on iOS (the owner, 2026-11-05, [Phase 2 A1](../implementations/2026-11-05-phase2-a0-a1-baselines-budget.md): "Lean"; 1.4.2 is 4,293,508 B, which the owner allowed on 2026-11-06, 640 B above 1.4.0 for the update check fix; before that it was what 1.4.0 shipped, 4,292,868 B, and before that the SDK 58 baseline, 3,856,208 B), measured with `npx expo export --platform ios --platform android --dump-sourcemap`.
**Target:** Phase 1 · **Status:** implemented (met by B1b `0d63145`, held after B2 `dd1e894`: iOS 3,430,632 B, −11.0 % against the baseline; Android 3,518,464 B. Re-measured at E3 before release. **Not met after B6** (2026-10-30): iOS 3,894,148 B, 37,940 B (0.98 %) over the baseline, all of it Expo Router ([B6 record §4.2](../implementations/2026-10-30-phase1-b6-expo-router.md#42-the-bytecode)); with B7 merged, 3,912,916 B (56,708 B, 1.47 % over). **Accepted for now by the owner, 2026-10-30, and revisited at E3** with B7's TTI numbers in hand (B6 §7.1, option a). D1 (2026-10-30): iOS 4,026,408 B with the in-house translator (ADR-0048), 4.41 % over the limit (D1 record §4.1); D1 after its finish fixes was 4,050,408 B, 5.04 % over; D2 built: 4,112,584 B, 6.65 % over (D2 record §3.9); build 56: 4,139,364 B, 7.34 % over. **At E3 (2026-11-01): iOS 4,287,144 B, 11.18 % over** the 3,856,208 B ceiling, +147,780 B since build 56, almost all of it D5's tour art ([Stage E record](../implementations/2026-11-01-phase1-stage-e.md) §4). **The owner accepted it, 2026-11-02 ("Ship build 59"), so the ceiling is amended to the shipped size.** That figure was build 58's code; `bce65cc`, the source of build 59, measures 4,292,868 B, 11.32 % over the old ceiling, with the choice-C mark from the merge. 1.4.1 measures 4,292,796 B. 1.4.2 measures 4,293,508 B ([1.4.2 record](../implementations/2026-11-06-v142-update-check-fix.md) §6). 1.5.0 at build 64 measures 4,600,384 B, 39,616 B under its ceiling ([F3 record](../implementations/2026-11-07-phase2-f3-measures.md)).) · **Verify:** A: the [B1b record](../implementations/2026-10-29-phase1-b1b-airports-asset.md) and the [B2 record](../implementations/2026-10-29-phase1-b2-mmkv-migration.md) bytecode tables · **Source:** [SDK 58 upgrade §6.1](../implementations/2026-10-29-expo-sdk-58-upgrade.md#61-local-gates-all-passed-at-every-step)

#### NFR-PERF-003
**Statement:** While a session runs, a component that doesn't display time shall not re-render. In the Reassure settings-only scenario, renders drop from 14 to ≤ 2, and the timer-text leaf renders once per displayed second.
**Target:** Phase 1 B4 · **Status:** implemented (B3 brought the settings-only scenario to 1; B4, 2026-10-30, made `<TimerText>` the only per-second commit: the leaf renders 1 + its displayed changes, and the Timer screen re-renders only on session changes. Counts in the [B4 record §4.4](../implementations/2026-10-30-phase1-b4-rerender-refactor.md#44-render-counts-measured). B5, 2026-10-30, turned the React Compiler on with every count unchanged, and made Jest compile app code as the app does: [B5 record §4.3](../implementations/2026-10-30-phase1-b5-react-compiler.md#43-render-counts-measured). B4 and B5 passed their device check on TestFlight build 45, 2026-10-30. B6, 2026-10-30, kept hidden tabs frozen with a route wrapper (`FreezeOnBlur`), but build 46 flickered on every tab switch; the B6 fix (`63f1db2`) replaced it: tabs render late (`LazyTab`) and are never hidden, Timer and Fly hold their overlays until focused, and Fly's frame callback stops while hidden. Every Reassure count unchanged; a hidden Timer's `<TimerText>` now commits once a second.) · **Verify:** T: `src/context/__tests__/rerenders.perf-test.tsx`, `src/screens/__tests__/screens.perf-test.tsx`, `src/screens/__tests__/timerScreenCommits.test.tsx`, `src/components/__tests__/TimerText.test.tsx`, `src/components/__tests__/reactCompiler.test.tsx`, `src/__tests__/router.test.tsx` · **Source:** PLAN-PHASE1 B4, B5, B6

#### NFR-PERF-004
**Statement:** Animations shall hold ≥ 58 fps median on the slowest supported test device, with no frame over 32 ms during the completion moment.
**Target:** Phase 1 D1 · **Status:** planned · **Verify:** D (release build)

#### NFR-PERF-005
**Statement:** Asset budgets: an icon ≤ 2 KB, an illustration ≤ 30 KB, a mode scene ≤ 120 KB, a UI sound ≤ 25 KB.
**Target:** Phase 1 C3, D4 · **Status:** planned (icons, illustrations and the mark met in C3 and C5, 2026-10-30: 79 assets within budget, checked by `scripts/art/check-budgets.mjs`; the UI sounds met in D4, 2026-10-30: three sounds of 11,199–14,069 B against 25,600 B, checked by `scripts/sound/build.mjs`, [D4 record](../implementations/2026-10-30-phase1-d4-sounds.md); the tour's art and babble met in D5, 2026-11-01: 133 assets within budget, [D5 assets record](../implementations/2026-11-01-phase1-d5-assets.md); mode scenes wait for their phases) · **Verify:** A

#### NFR-PERF-006
**Statement:** Shared-session skew between two phones shall be ≤ 250 ms, and a partner state change shall be visible within 1 s at p95.
**Target:** Phase 3 · **Status:** planned · **Verify:** D · **Source:** PLAN-REHAUL §8.1

#### NFR-PERF-007
**Statement:** The Lighthouse mobile scores shall be at least:

| | Performance | Accessibility | Best Practices | SEO |
|--|-------------|---------------|----------------|-----|
| Marketing site | 95 | 95 | 95 | 95 |
| Web app | 85 | 95 | 95 | — |

**Target:** Phase 6 · **Status:** planned · **Verify:** T (Lighthouse CI) · **Source:** baseline in `docs/baselines/2026-10-29/`

#### NFR-PERF-008
**Statement:** The app shall measure cold start on real phones. After each clean cold start, an install shall send one report holding only its start-up group, its time to interactive, the iPhone model, the iOS version and the app build, with no identifier. A Settings switch, on by default, turns it off, and then the app sends nothing. Each install joins one of two groups once, at random, half and half.
**Target:** Phase 2 · **Status:** implemented (reports arrive from TestFlight builds 63 and 64, and the switch stops them, [F3 record](../implementations/2026-11-07-phase2-f3-measures.md)) · **Verify:** T: `supabase/tests/startup_reports.test.sql`, `src/startup/__tests__/startupReport.test.ts`; D: reports arrive from TestFlight · **Source:** the owner, 2026-11-05 ([ADR-0051](../architecture/adr/0051-anonymous-start-up-reports.md))

#### NFR-REL-001
**Statement:** Crash-free sessions shall be ≥ 99.8 %.
**Target:** Phase 2 · **Status:** planned · **Verify:** A: App Store Connect's crash data, and Play Console's Android vitals; there is no Sentry ([ADR-0050](../architecture/adr/0050-small-client-and-no-sentry.md)); T: the Android config changes, `src/constants/__tests__/appConfig.test.ts`
**Known deviation:** DEF-016, Android only, fixed for Android build 1; see [§3.4](#34-known-deviations-as-built-found-2026-10-30).

#### NFR-REL-002
**Statement:** No update shall lose user data. See [FR-MIG-001](#fr-mig-001).
**Target:** every release · **Status:** implemented · **Verify:** T + D

#### NFR-REL-003
**Statement:** Every CI gate shall be green on the commit a store build is made from: typecheck, lint with 0 errors, and all tests.
**Target:** now · **Status:** implemented · **Verify:** I: [CI workflow](../../.github/workflows/ci.yml)

#### NFR-SEC-001
**Statement:** Row-level security shall be on for every table, tested so that a stranger can't read a couple's rows and a member can't write another couple's.
**Target:** Phase 2 · **Status:** planned · **Verify:** T (pgTAP)

#### NFR-SEC-002
**Statement:** No secret shall ship in the client or the repo, which is **public**. Only publishable keys (the Supabase anon key, AdMob ids) are allowed in `app.json`.
**Target:** now · **Status:** implemented · **Verify:** I

#### NFR-PRIV-001
**Statement:** Data shall be minimised. Analytics events are bucketed, carry no personal data and are kept for 90 days. There is no third-party tracking, so no App Tracking Transparency prompt. In 1.5.0 the only such data is the start-up report ([NFR-PERF-008](#nfr-perf-008)).
**Target:** Phase 2 · **Status:** planned · **Source:** PLAN-REHAUL §4.3

#### NFR-PRIV-002
**Statement:** A privacy policy (EN/TR) shall describe exactly what is collected, replacing the README's out-of-date "no server connections" claim.
**Target:** Phase 2 · **Status:** planned

#### NFR-A11Y-001
**Statement:** Text and background pairs shall meet a contrast of 4.5:1 for body text and 3:1 for large text and icons.
**Target:** Phase 1 C1 · **Status:** implemented (C1, 2026-10-30: all 52 declared pairs pass in both free themes; the screens adopt the tokens in D1–D2) · **Verify:** T: `src/theme/__tests__/contrast.test.ts`; T (`npm run check:contrast`, blocking in CI)

#### NFR-A11Y-002
**Statement:** Touch targets shall be at least 44×44 pt on iOS and 48×48 dp on Android.
**Target:** Phase 1 (C3, D1) · **Status:** planned · **Verify:** I + D

#### NFR-A11Y-003
**Statement:** The app shall support Dynamic Type up to the largest size with nothing clipped, and VoiceOver labels on every control.
**Target:** Phase 1 D3, E2 · **Status:** planned · **Verify:** D

#### NFR-A11Y-004
**Statement:** With Reduce Motion on, translate, scale, particles and overshoot shall be dropped, keeping opacity and colour. Every gesture shall have a non-gesture alternative.
**Target:** Phase 1 D1 · **Status:** planned (D1: Reduce Motion handled for every new motion: press dimming, the sticker fade, no indicator slide, the welcome's fade; the D1 device check confirmed it. E2 checks Reduce Motion again on the release candidate.) · **Verify:** D

#### NFR-I18N-001
**Statement:** All user-visible strings shall be externalised. Turkish casing shall use `tr-TR` (İ/ı), and the display face shall cover Turkish glyphs with tabular figures.
**Target:** Phase 1 C2, D3 · **Status:** implemented (D1: Baloo 2 embedded (Latin + Turkish, `fi`/`fl` off, `art/type/build-fonts.py`), every timer tabular, the i18n plumbing with `tr-TR` casing; D3 extracted the remaining strings, held by the raw-text check `src/__tests__/noRawText.test.ts`; the device check in Turkish passed on builds 56 and 58) · **Verify:** I + D

#### NFR-UX-001
**Statement:** The product shall never punish: no dying pets, no lost gardens, no guilt copy.
**Target:** all phases · **Status:** implemented · **Verify:** I · **Source:** PRODUCT.md principles

#### NFR-UX-002
**Statement:** No emoji shall render as an icon in the UI. Emoji are allowed only in user text and push copy.
**Target:** Phase 1 D2 · **Status:** planned · **Verify:** T (a grep check over `src/`)

#### NFR-UX-003
**Statement:** Primary screens shall score ≥ 16/20 in the Impeccable native audit.
**Target:** Phase 1 D1 · **Status:** implemented (Classic's native audit 16/20 and critique 35/40 at D1 (`ce388d0`), from source; the D1 device check confirmed it. D2 audited the other primary screens after its fixes: Stats 16/20, Settings 18/20, Notes 17/20. The welcome scored 19/20 at D1 and the tour 18/20 at D5.) · **Verify:** I

#### NFR-MAINT-001
**Statement:** Every meaningful change shall come with an implementation record and keep the docs check green ([DOCS.md](../process/DOCS.md)).
**Target:** now · **Status:** implemented · **Verify:** I + T (`scripts/docs/check-docs.mjs`)

#### NFR-MAINT-002
**Statement:** Every implemented `Must` requirement shall have at least one automated test or a recorded device check in [TRACEABILITY.md](../testing/TRACEABILITY.md).
**Target:** v1.4.0 · **Status:** planned · **Verify:** A

#### NFR-PORT-001
**Statement:** The same codebase shall build for iOS, the web and (when it returns) Android. A feature that can't run on a platform is hidden there, never crashes ([FR-FLY-003](#fr-fly-003)).
**Target:** all phases · **Status:** implemented · **Verify:** T + D

### 3.4 Known deviations (as built, found 2026-10-30)

These are places where the code at `5b10a78` doesn't fully meet a requirement marked `implemented`. They were found while the architecture was being documented and checked against the code. Each is fixed in the plan task named, and the fix comes with a test.

| ID | Requirement | Deviation | Evidence | Severity | Fix in |
|----|-------------|-----------|----------|----------|--------|
| DEF-001 | FR-STA-001, FR-STA-002 | Fly Mode credits its minutes without the session's start day or id, so a Fly session that crosses midnight counts toward the wrong day, and a replayed completion isn't de-duplicated. | `FlyModeScreen.tsx:382` calls `stats.incrementFocus(minutes)`; Pomodoro passes both (`useTimer.ts:112`) | Medium | **Fixed** in Phase 1 B3 (`7863e50`) |
| DEF-002 | FR-STA-002 | The de-duplication key `lastAppliedSessionId` isn't restored when stats load, so it only protects within one run. Across a restart, only the clock's `endAt` guard prevents a double credit. | `useStats.ts:118–145` rebuilds state without it | Low | **Fixed** in Phase 1 B3 (`71d836f`) |
| DEF-003 | FR-STA-005 | The streak's "yesterday" is computed from the current date, not the credited day. A goal reached by a session that started before midnight and finished after it can reset the streak to 1. | `useStats.ts` (`yesterdayKeyDate = new Date()`), versus the credited `dayKey` | Low | **Fixed** in Phase 1 B3 (`7863e50`) |
| DEF-004 | FR-TMR-005 | **Reproduced in Phase 1 B3, and wider than suspected:** a session of **either** kind that ends while the app is killed is cleared on relaunch with no credit. `NavigationContainer` renders nothing until `Linking.getInitialURL()` resolves (up to 150 ms), so the screens subscribe after the clock's cold-start completion has fired. Since B2's MMKV load (microtasks) this happens every time; on v1.3.1 it was a race. Affects TestFlight build 43. | `useSessionClock.ts` mount effect; React Navigation 7.5.1 `NavigationContainer.tsx:121–135`; B1 lazy load | **High** (since B2) | **Fixed** in Phase 1 B3 (`e04cc8c`): completions wait for a handler of their kind ([B3 §0](../implementations/2026-10-30-phase1-b3-zustand-stores.md)); device check passed on `v1.4.0-tf.44`, 2026-10-30. Under Expo Router (B6) the iOS navigator no longer waits for the launch URL; the fix stays load-bearing for Fly's lazy load, deep-link launches into another tab, and Android ([B6 §3.7](../implementations/2026-10-30-phase1-b6-expo-router.md#37-def-004-under-expo-router)) |
| DEF-005 | FR-NTF-001 | When scheduling the session-end notification takes more than 1 s, its id is dropped. That notification can't be cancelled, so a paused or skipped session may still alert. | `useTimer.ts:158–170` (`Promise.race` with a 1 s timeout), and the same race in `useTimer.ts`'s start and both of `FlyModeScreen.tsx`'s calls | Low–Medium | **Fixed in Phase 2 A4, for 1.5.0** (the owner, 2026-11-05: "Fix it in 1.5.0"). All four places now use `scheduleSlotEnd` and `rescheduleSlotEnd` in `useNotifications.ts`: a late id is kept on a running slot, or cancelled if the slot has moved on ([A4 record](../implementations/2026-11-05-phase2-a4-def-005.md)) |
| DEF-006 | FR-ADS-001 | The Stats screen shows an AdMob **banner** outside `AdPolicy`, including during a running session; the requirement covers interstitials only. | `StatsScreen.tsx:297` | Product decision | Phase 1 D2: keep it under the policy, or remove it |
| DEF-007 | FR-SET-001 | The `sound` setting has no effect yet (sounds arrive in D4), and the tab bar's haptic ignores the Haptics setting. | `tabPressHaptic.ts` (was `HapticTab.tsx`, until B6); no reader of `settings.sound` | Low | Sound **fixed** in Phase 1 D4: the Sound switch plays and silences the three UI sounds (`0e70b1a`; device check passed on `v1.4.0-tf.56` and `v1.4.0-tf.58`); haptics **fixed** in B3 (`ca21ef0`; device check passed on `v1.4.0-tf.44`, 2026-10-30) |
| DEF-008 | FR-SET-001 | **Found on TestFlight build 46 (2026-10-30), present since v1:** on iPhone the five Settings number fields (the durations, "Long break every N sessions", the custom goal) open the number pad, which has no return key, and nothing in Settings dismissed it. A field couldn't be left once edited, so its value applied only on the next tap elsewhere. | `SettingsScreen.tsx` at `v1.3.1` and `3369418`: `keyboardType="number-pad"`, no `keyboardDismissMode`, accessory view or `Keyboard.dismiss()` | Medium | **Fixed** 2026-10-30: a "Done" bar above the number pad and dismiss on scroll ([record](../implementations/2026-10-30-settings-keyboard-dismiss.md)); device check passed on TestFlight build 47 (2026-10-30). Reopened by the build 48 device check: on the New Architecture an `InputAccessoryView` binds to the first input carrying its `nativeID` and no other, so the shared Done bar reached Focus only. Fixed 2026-10-30 (`cec4319`) with one bar per field. **Closed in D2:** Settings sets every bounded number on the system wheel (`@react-native-picker/picker`), so no number field opens the number pad, and the deprecated `InputAccessoryView` is gone |
| DEF-009 | — (App Store Review Guideline 2.5.4) | **Found by App Review, 2026-11-03, on 1.4.0 (59):** the app declares `audio` in `UIBackgroundModes`, but nothing in it plays in the background. Every `setAudioModeAsync` call leaves `shouldPlayInBackground` at its default, `false`, so the UI sounds, the babble and Fly's hum stop when the app leaves the foreground. | `app.json` lists `"expo-audio"` with no options (since `c7135f3`, SDK 56); `expo-audio` 58.0.10 `plugin/build/withAudio.js:22` defaults `enableBackgroundPlayback` to `true` and pushes `audio` at `:28–35` | **High:** the next submission is rejected while it remains | **Closed, 2026-11-05.** Fixed in `5c2fe1c`, pinned by `src/constants/__tests__/appConfig.test.ts`. 1.4.1 (build 61) passed App Review with no 2.5.4 finding and went live at 2026-11-05T19:04:08Z ([record](../implementations/2026-11-03-def-009-background-audio-mode.md)) |
| DEF-009 | FR-ADS-001 | The Stats banner didn't show on TestFlight build 46 (it did on build 45). The interstitial works. Nothing in the banner's code or B7's proved a cause. | Device report, build 46; [B6 §9.1](../implementations/2026-10-30-phase1-b6-expo-router.md) | Medium | **Fixed** 2026-10-30: the banner shows on TestFlight build 47 (owner-reported). The B6 fix (`63f1db2`: `1fc37d8`, `16a6752`, `1865f75`) makes it wait for Stats' first focus and reports its load result in B7's hidden panel. Build 46's cause is unconfirmed, since that panel line wasn't recorded ([B6 §6.6](../implementations/2026-10-30-phase1-b6-expo-router.md)) |
| DEF-010 | FR-TMR-011 | **Reported by the owner, 2026-11-12, on 1.5.0 (64), present since v1:** nothing in the app keeps the screen on, so iOS's Auto-Lock (30 s to 5 min with no touch) locks the phone in every session, in Ring, the facing pages and Fly. The lock stops Fly's hum and holds the finish sound and the love note until unlock. Development builds hide it: Expo's dev wrapper keeps the screen awake. (The two rows above share the ID DEF-009; this one is DEF-010.) | No idle-timer code at `v1.5.0` or in any commit; `expo/src/launch/registerRootComponent.tsx:42-45`; [the audit](../implementations/2026-11-12-screen-sleep-audit.md) | High | **Fixed in 1.5.1:** `useKeepScreenAwake`, mounted by StoreGate, holds the screen while a session runs ([the fix](../implementations/2026-11-12-v151-screen-sleep-fix.md)); the TestFlight device check is pending |
| DEF-011 | FR-NTE-001, FR-NTE-003, FR-ADS-001 | **Reported by the owner, 2026-11-15, on 1.5.0 (64), present since 1.4.0 (D1's native sheet):** closing the love note pops its route and gives the Timer its focus back in one commit; the route's cleanup empties the sheet's store just before the Timer's effect looks at it, while `showLoveNoteCard` is still true, so the note looked due and unshown and a second sheet opened: your partner's next note, or your own after their only one, or your own twice. **Observed in Jest:** the interstitial was asked for in between, with the first sheet's route gone and the second push queued (the router applies it a render later). **Inferred from the native source, not seen on a device:** iOS refuses to present the ad from a view controller whose sheet is still being dismissed, the SDK reports that as an error, and before 1.5.2 a refused ad was dropped with nothing loaded in its place, so the next chance was lost too. Fly asked for its ad the same way as a partner's note closed. | `TimerScreen.tsx` at `v1.4.0` (`635eb0a`, the effect at `:167–179`); `expo-router/build/global-state/RoutingQueueDrainer.js`; `RNGoogleMobileAdsCommon.mm:239–247` (a view controller being dismissed is skipped, so the ad is presented from one still presenting); reproduced in `src/__tests__/router.test.tsx` before the fix ([the record](../implementations/2026-11-15-v152-note-sheet-once.md)) | High | **Fixed in 1.5.2:** the Timer opens the sheet once per note due; the interstitial waits `INTERSTITIAL_SETTLE_MS` of calm in Classic and in Fly; and a failed show loads the next ad at once ([the record](../implementations/2026-11-15-v152-note-sheet-once.md)). The double sheet is fixed and tested; whether the ad now shows needs the TestFlight device check, which is pending |
| DEF-012 | FR-NTF-001 | **Found on the Android 15 emulator, 2026-11-25, on 1.5.2's first Android preview build (EAS `a5522c6f`), Android only:** a phase's end alert is scheduled as an inexact alarm, because `expo-notifications` asks for an exact one only when `AlarmManager.canScheduleExactAlarms()` is true and the app declared neither exact-alarm permission. Android may deliver an inexact alarm up to 75 % of the wait late. Measured: a 1-minute focus, due 12:39:37.9, posted "Focus complete" 45.0 s late, at the end of its window (`dumpsys alarm`: `window=+44s991ms`). So a 25-minute focus on a locked phone could alert up to about 19 minutes late. iOS delivers on time. | `expo-notifications` `ExpoSchedulingDelegate.kt`, `setupAlarm` (`setAndAllowWhileIdle` when exact alarms aren't allowed); `dumpsys alarm` and `dumpsys notification` on the emulator ([the record](../implementations/2026-11-25-android-build1.md)) | High (Android) | **Fixed for Android build 1** (the owner's choice, 2026-11-25): `plugins/withExactAlarms.js` declares `USE_EXACT_ALARM`, plus `SCHEDULE_EXACT_ALARM` up to API 32, so the alert is an exact alarm. Google Play asks for an exact-alarm declaration in Play Console. **Checked on the emulator** with the second preview build (`0e4206bd`): `window=0`, `exactAllowReason=policy_permission`, and "Focus complete" posted 39 ms after its time ([the record](../implementations/2026-11-25-android-build1.md)) |
| DEF-013 | FR-NTF-002 | **Found on the Android 15 emulator, 2026-11-25, on preview `0e4206bd`, Android only:** turning on the daily reminder popped three time dialogs at once: 8:00, 10:00 PM and 7:00 PM, the quiet hours' end and start and the reminder's time. Once they were cancelled, the rows showed no time and had nothing to tap. `TimeRow` mounts `@react-native-community/datetimepicker` with `display="compact"`, an iOS mode. On Android the component opens its dialog the moment it mounts and draws nothing in the row. | `SettingsList.tsx`, `TimeRow`; the library's `DateTimePickerAndroid.android.js`; screenshots `36-cancel-1…4` ([the record](../implementations/2026-11-25-android-build1.md)) | High (Android) | **Fixed for Android build 1, in Jest only so far:** on Android the row shows its time and opens the dialog with `DateTimePickerAndroid.open` when it's tapped (`timeRowAndroid.test.tsx` fails on `master`'s `TimeRow`). The emulator check waits for the next preview build |
| DEF-014 | FR-ONB-001 | **Found on the Android 15 emulator, 2026-11-25, present in `master`'s preview `a5522c6f`, Android only, cosmetic:** the tour's scrim doesn't dim the page to the left and right of the opening. A strip in the scrim's colour, under 1 px in `a5522c6f` and about 6 px in `0e4206bd`, crosses the opening at its vertical centre, with a gap at its horizontal centre. The top and bottom panels and the ring are right. **Inferred, not proven:** the two side panels, the only ones scaled (`scaleY: h/H`), keep the values of the opening's first, nearly closed animation frame on Android. | `TourLayer.tsx`, `Scrim`'s `side()`; pixel samples of `02-after-start` and `09-replay-7s` ([the record](../implementations/2026-11-25-android-build1.md)) | Low (Android) | Open. Planned for a closed-track update: Android's side panels animate `height` rather than `scaleY`, checked on the emulator. With animations off the strip is gone but the sides stay undimmed (preview `f912401f`) |
| DEF-015 | FR-ONB-001 | **Found on the Android 15 emulator, 2026-11-25, Android only, intermittent:** the first-run tour sometimes ends as it reaches Notes, so its last two beats, the Notes step and the invitation to Start, never show. In 4 of 7 runs of preview `f912401f` and 1 of 3 runs of `0e4206bd`, Next on the Stats lead opened Notes with no tour, and Stats and the Timer showed none either. A relaunch didn't resume it, so `finish()` ran (the stored progress was marked seen). No session started, and every tap landed on a Next button. `master`'s `a5522c6f` passed 3 of 3, but with pairing on its tour has a pair step after Notes, so the comparison isn't like for like. Every run had the emulator's animations off (software rendering), which the app takes as Reduce Motion. **Cause unknown.** | Screenshots `b3r1`…`b3r7`, `b2r1`…`b2r3`, `mr1`…`mr3` and `b2r3-relaunch` under `C:\Android\devicecheck\2026-11-25-v152\build1-p3b\` ([the record](../implementations/2026-11-25-android-build1.md)) | Medium (Android) | Open. Next: a build that logs every `finish()` and `next()` with its caller, to name the path; then the fix, in a closed-track update |
| DEF-016 | NFR-REL-001 | **Found on the Android 15 emulator, 2026-11-25, present in every 1.4 and 1.5 Android build, Android only:** changing the font size, the display size or bold text while the app is in memory crashes it at the next `router.push`, such as the Modes button: "The imperative router is unavailable before the first render has finished". Those settings aren't in the activity's `android:configChanges`, so Android recreates the activity; the JavaScript runtime survives, but Expo Router's imperative API doesn't come back with the new root. Reproduced every time on `master`'s `a5522c6f` and on `f912401f`: Modes opens, then `wm density` or `settings put system font_scale`, then Modes crashes. iOS never recreates its view controller for these. | The crash log (`JavascriptException` from `throwBeforeFirstRender`, in a press handler); the introspected `MainActivity` `configChanges` ([the record](../implementations/2026-11-25-android-build1.md)) | High (Android) | **Fixed for Android build 1** (`8b79df8`): `plugins/withConfigChanges.js` adds `fontScale`, `density` and `fontWeightAdjustment`, so Android hands the change to the running activity and React Native updates the window metrics instead. **Checked on the emulator** with preview `e44c8a48`. After `wm density 360` and after `font_scale 1.3`, Modes opened with no crash. The text re-laid out at the larger size with no second `Running "main"` in the log, so nothing remounted, and the crash buffer stayed empty |

---

## 4. Verification

Each requirement names its method (T, D, I or A). The current mapping of requirements to tests, docs and status is generated in [TRACEABILITY.md](../testing/TRACEABILITY.md); how the tests are organised and gated is in the [test strategy](../testing/TEST-STRATEGY.md).

## 5. Data requirements

The v1 on-device keys and their shapes are pinned by the A3 fixtures (`src/__fixtures__/storage/v131.ts`) and listed in the [architecture §8](../architecture/ARCHITECTURE.md). The v2 cloud schema (14 tables, indexes and RLS) is specified in [PLAN-REHAUL §4.3](../implementations/2026-10-29-couples-rehaul-plan.md#43-database-schema-indexes-and-rls) and becomes its own data-model document in Phase 2.

## 6. Open issues (TBD)

| Item | Owner | Needed by |
|------|-------|-----------|
| The public name. Candidates: Pomo Pair, Tomatwo, Pomo & Doro, Two Tomatoes. Tomatwo and Two Tomatoes conflict with the no-tomato direction (ADR-0047, 2026-10-30). | Owner (store and trademark check) | Phase 7 |
| A custom domain, needed now because `*.vercel.app` was unreachable from the owner's network | Owner | Phase 2 (invites) |
| Plus pricing | Owner, after a competitor check | Phase 5 |
| The Android return date (Play's closed-test rule) | Owner | — |
| The version number for each of Phases 2–6 | Owner + roadmap | Each phase's plan |
| Which v1.x versions actually reached users (only 1.3.1 is recorded) | Owner | [CHANGELOG.md](../../CHANGELOG.md) |

## 7. Change history

| Version | Date | Change |
|---------|------|--------|
| 1.0 | 2026-10-30 | First SRS: as-built v1.3.1 + Phase 0/1 work, and the v2 rehaul requirements from PLAN-REHAUL and PLAN-PHASE1 |
| 1.1 | 2026-11-02 | Phase 1 Stage D applied at its merge ([Stage D plan](../implementations/2026-10-30-phase1-stage-d.md) §9): FR-ONB-001 and FR-ONB-002 added (§3.2.18); FR-TMR-010, FR-STA-003, FR-SET-001 and FR-SET-005 amended; FR-SET-002, FR-SET-004, FR-SET-005, FR-NTE-002, NFR-I18N-001 and NFR-UX-003 implemented; DEF-007 and DEF-008 closed |
| 1.2 | 2026-11-05 | Phase 2: the owner's decisions while building ([plan §0.3](../implementations/2026-11-05-phase2-plan.md#03-changed-while-building-2026-11-05)): NFR-PERF-008 added; NFR-PERF-001, NFR-PERF-002, NFR-REL-001, NFR-PRIV-001, FR-ACC-002 and FR-PAR-003 amended |

## Backlinks
<!-- backlinks:start -->
- [Changelog](../../CHANGELOG.md)
- [Contributing](../../CONTRIBUTING.md)
- [Valentine Pomodoro](../../README.md)
- [Documentation map](../README.md)
- [Architecture — Valentine Pomodoro (as built, and the v2 target)](../architecture/ARCHITECTURE.md)
- [An account only at pairing, with Sign in with Apple only, and pairing by code only](../architecture/adr/0049-account-only-at-pairing.md)
- [A small Supabase client of our own, and no Sentry, in 1.5.0](../architecture/adr/0050-small-client-and-no-sentry.md)
- [Anonymous start-up reports from every install, with two random groups](../architecture/adr/0051-anonymous-start-up-reports.md)
- [Original v1 implementation plan (2026-01-07)](../history/2026-01-07-v1-plan.md)
- [Documentation system, release history and branch cleanup](../implementations/2026-10-30-documentation-system.md)
- ["Phase 1 B3: Zustand stores, hydrated synchronously from MMKV"](../implementations/2026-10-30-phase1-b3-zustand-stores.md)
- ["Phase 1 B4: the re-render refactor (clock store, UI-thread ring, frozen tabs)"](../implementations/2026-10-30-phase1-b4-rerender-refactor.md)
- ["Phase 1 B5: the React Compiler on, its lint rules back to error"](../implementations/2026-10-30-phase1-b5-react-compiler.md)
- ["Phase 1 B6: Expo Router with native tabs"](../implementations/2026-10-30-phase1-b6-expo-router.md)
- ["Phase 1 B7: deferred start-up work, and an on-device TTI probe"](../implementations/2026-10-30-phase1-b7-deferred-startup.md)
- ["Phase 1 D4: the SoundCraft sound set, and Fly's loop re-encoded"](../implementations/2026-10-30-phase1-d4-sounds.md)
- ["Phase 1 Stage C (C1–C4): the Sticker Diary design system, display face, Classic brief and art"](../implementations/2026-10-30-phase1-stage-c-design.md)
- ["Phase 1 Stage D (D1–D4): the screens in the Sticker Diary design, plan"](../implementations/2026-10-30-phase1-stage-d.md)
- ["Settings: the number pad can be dismissed (DEF-008)"](../implementations/2026-10-30-settings-keyboard-dismiss.md)
- ["URGENT: remove the unused audio background mode before the next submission (DEF-009)"](../implementations/2026-11-03-def-009-background-audio-mode.md)
- ["Phase 2 A0 and A1: the baselines on 1.4.1, and the size budget for 1.5.0"](../implementations/2026-11-05-phase2-a0-a1-baselines-budget.md)
- ["Phase 2 A2: the PAIRING_ENABLED flag and ADR-0049"](../implementations/2026-11-05-phase2-a2-pairing-flag.md)
- ["Phase 2 A3: the design of pairing, your partner's day and the account screens"](../implementations/2026-11-05-phase2-a3-design.md)
- ["Phase 2 A4: a slow session-end notification keeps its id (DEF-005)"](../implementations/2026-11-05-phase2-a4-def-005.md)
- ["Phase 2 B1: supabase/ in the repo, and this phase's tables"](../implementations/2026-11-05-phase2-b1-tables.md)
- ["Phase 2 B2: row-level security, tested with pgTAP in CI"](../implementations/2026-11-05-phase2-b2-rls.md)
- ["Phase 2 B3: the database functions and the delete-account Edge Function"](../implementations/2026-11-05-phase2-b3-functions.md)
- ["Phase 2 B4: the table and function for anonymous start-up reports"](../implementations/2026-11-05-phase2-b4-startup-reports.md)
- ["Phase 2 C1: the small Supabase client, and Sign in with Apple"](../implementations/2026-11-05-phase2-c1-client.md)
- ["Phase 2 C2: TanStack Query for paired users only, and a launch test for solo users"](../implementations/2026-11-05-phase2-c2-home.md)
- ["Phase 2 C3: a paired person's day reaches the server"](../implementations/2026-11-05-phase2-c3-report-day.md)
- ["Phase 2 C4: the phone's side of the anonymous start-up report"](../implementations/2026-11-05-phase2-c4-startup-report.md)
- ["Phase 2 D1: Sign in with Apple and pairing by code"](../implementations/2026-11-05-phase2-d1-pairing.md)
- ["Phase 2: GitHub deploys database changes on merge"](../implementations/2026-11-05-phase2-deploy.md)
- ["Phase 2 (v1.5.0): accounts, pairing by code, your partner's day and notes to them, plan"](../implementations/2026-11-05-phase2-plan.md)
- ["Phase 2 D2: your partner's day"](../implementations/2026-11-06-phase2-d2-partner.md)
- ["Phase 2 D3: notes to your partner"](../implementations/2026-11-06-phase2-d3-notes.md)
- ["Phase 2 D4: your account: unpair, delete, and download your data"](../implementations/2026-11-06-phase2-d4-account.md)
- ["Phase 2 D5: the 1.5 version tutorial"](../implementations/2026-11-06-phase2-d5-tutorial.md)
- ["Phase 2 E2: the privacy policy, in English and Turkish"](../implementations/2026-11-06-phase2-e2-privacy-policy.md)
- [2026-11-06 — Update check audit: why the app said "latest version 1.4.0"](../implementations/2026-11-06-update-check-audit.md)
- [2026-11-06 — 1.4.2: the update check finds new versions when they're out](../implementations/2026-11-06-v142-update-check-fix.md)
- [2026-11-12 — Screen sleep audit: why the phone locks itself during a session (DEF-010)](../implementations/2026-11-12-screen-sleep-audit.md)
- [2026-11-12 — 1.5.1: the screen stays on while a session runs (DEF-010)](../implementations/2026-11-12-v151-screen-sleep-fix.md)
- [2026-11-13 — Mac version audit: can Valentine Pomodoro ship on the Mac?](../implementations/2026-11-13-mac-version-audit.md)
- [2026-11-15 — Crash reports audit: how to get a stack trace without a Mac](../implementations/2026-11-15-crash-reports-audit.md)
- [2026-11-15 — 1.5.2 on the Mac: an always-on banner, and the display kept on](../implementations/2026-11-15-v152-mac.md)
- [2026-11-15 — 1.5.2: one note after each focus, and the ad that follows it (DEF-011)](../implementations/2026-11-15-v152-note-sheet-once.md)
- [2026-11-25 — Android build 1 for the Play closed test: what changed, and the emulator checks](../implementations/2026-11-25-android-build1.md)
- ["Saved database health checks in the SQL Editor"](../implementations/2026-12-30-saved-database-health-checks.md)
- [Design workflow — Impeccable, Apple HIG and Emil Kowalski skills](../process/DESIGN-WORKFLOW.md)
- [Documentation conventions](../process/DOCS.md)
- [Roadmap — Valentine Pomodoro v2](../roadmap/ROADMAP.md)
- [Status snapshot 2026-10-30](../status/2026-10-30-status.md)
- [Test strategy](../testing/TEST-STRATEGY.md)
- [Requirements traceability (generated)](../testing/TRACEABILITY.md)
<!-- backlinks:end -->
