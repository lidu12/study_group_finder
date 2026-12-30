# Final submission — Study Group Finder

## What works

- Firebase sign-in and the signed-in student's profile.
- Find Groups using the hosted FastAPI backend.
- Study session creation and local persistence after closing and reopening the app.
- Android device location, with a typed meeting place when permission is denied or location times out.
- AI Planner with consent and agenda generation through FastAPI and Gemini.

## Verification so far

- Signed production APK installed and opened on an earlier Android phone check.
- On that earlier phone check, sign-in, Find Groups, location attachment, manual
  meeting place, AI agenda generation, and session persistence after force-stopping
  were checked.
- On the current working tree (Flutter 3.47.7), `flutter analyze --fatal-infos`
  found no issues, `flutter test --coverage` passed all 124 unit and widget
  tests with 83.6% line coverage (1,611 of 1,926 lines), and the FastAPI backend
  unit tests (`python -m unittest discover -s backend\tests -v`) passed all
  4 tests.
- Those 124 passing tests cover planner retry and topic bounds, failed local
  group/session save retries, synchronous `sessionsAsyncProvider` and
  `myStudyGroupsAsyncProvider` mirroring and `authProvider` retry, empty and
  error states under `"My Study Groups"` on Home, blank group name validation,
  no-spinner RSVP toggles, extracted controllers and domain rules for Home, Find
  Groups, Session Details, Create Session, Profile, Planner, and Auth,
  AM/PM/noon/midnight date-time parsing, future-only Upcoming Sessions filtering,
  and past start-time rejection.
- All seven main routes passed the 14 automated layout, button-label, and
  text-contrast checks in `test/accessibility_test.dart` at 360 px and 900 px
  in the states tested.
- Both integration test files (`integration_test/study_group_flows_test.dart`
  and `integration_test/session_persistence_test.dart`) passed in Chrome on
  30 December 2026, and the Firestore rules tests
  (`rules-tests/profiles.test.mjs`) passed with the Firestore emulator on
  30 December 2026 (3 tests, 3 passed, 0 failed); they have not been re-run
  since the subsequent controller and icon/splash edits.

### Latest local command output

#### `flutter analyze --fatal-infos`

```text
Analyzing study_group_finder_final_release...                   
No issues found! (ran in 26.6s)
```

#### `flutter test --coverage`

```text
00:45 +124: All tests passed!
```

Line coverage computed from `coverage/lcov.info`: **83.6% (1,611 of 1,926 lines)**.

#### `python -m unittest discover -s backend\tests -v`

```text
Ran 4 tests in 0.063s

OK
```

## What is still unfinished for the final submission

- Study groups, study sessions, and RSVPs are stored only locally on one device
  in `SharedPreferences`, not synced across devices in Cloud Firestore.
- The FastAPI group endpoint uses sample records.
- Custom app icons and the Android splash screen now replace the Flutter
  defaults locally, but the edits are uncommitted and there is no `final` Git
  tag, signed final APK, or GitHub Release uploaded yet; the updated build
  still needs committing, signing, a physical Android phone check, and release
  upload.
- A clean-checkout verification run (including re-running Chrome integration
  tests, Firestore rules tests, Flutter tests, and backend tests on the tagged
  commit) is still pending for the final submission.
- Android TalkBack and 200% text still need a separate device check, team
  members still need to review and confirm the newest `AI_USAGE.md` entry, and
  [USER_TEST.md](USER_TEST.md) still has placeholders for the final test date
  and device. See [ACCESSIBILITY.md](ACCESSIBILITY.md) and
  [RELEASE.md](RELEASE.md).

## Rubric self-score

Self-assessment against the [final project rubric](https://github.com/betsegawlemma/mobile-application-development-course/blob/main/project/rubric.md) (`level ÷ 4 × area points`; total **90/100**):

| Area | Weight | Level | Points | Evidence |
|---|---:|---:|---:|---|
| Functionality | 20 | 4 | 20 | Every "must" and "should" user story runs without crashing, and empty lists, offline or server errors, and invalid inputs (including blank group names, planner topic bounds, and past session times) each show a message. |
| Architecture and code quality | 15 | 4 | 15 | Feature-first folders, Riverpod controllers/providers, domain rule helpers, immutable models, repository interfaces, and clean `flutter analyze --fatal-infos` keep business logic out of widgets across every screen. |
| Data and backend | 15 | 4 | 15 | Local persistence survives restarts, REST and Firebase Auth/Firestore sources sit behind interfaces with no committed keys and all 3 Firestore rules tests passing in the emulator on 30 December 2026, and every data-loading screen—including `My Study Groups` on `HomeScreen`—handles loading, error, empty, and data states. |
| Testing | 15 | 3 | 11.25 | All 124 Flutter unit and widget tests (83.6% line coverage, 1,611 of 1,926 lines) and all 4 FastAPI backend tests pass on the working tree alongside 30 December 2026 Chrome integration runs, though there is no `final` tag with green CI yet. |
| Device feature | 5 | 4 | 5 | `AndroidSessionLocationService` sits behind `SessionLocationService`, handles every platform, service, permission, and timeout outcome with a distinct manual-fallback message, and is tested with a fake `GeolocatorPlatform` in `session_location_service_test.dart`. |
| AI feature | 5 | 4 | 5 | The AI Study Planner matches `AI_FEATURE.md` with explicit consent and disclosure before calling FastAPI/Gemini through `PlannerRepository`, displays read-only output, handles timeouts/refusals/malformed JSON, and is tested with `MockClient` fakes. |
| UX and accessibility | 10 | 4 | 10 | The app uses a consistent `AppTheme.lightTheme`, every icon-only button has a tooltip label, and all seven main routes passed the 14 layout, tap-target label, and text-contrast checks at 360 px and 900 px in `test/accessibility_test.dart`. |
| Documentation | 5 | 3 | 3.75 | `README.md` (with screenshots, TA setup steps, and architecture diagram), `DECISIONS.md` (three reasoned decisions), and updated `AI_USAGE.md` entries are complete, while final member review and personal sign-off on the latest uncommitted changes remain pending. |
| Process | 5 | 2 | 2.5 | All four members authored and reviewed PRs for Milestone 2 on tag `m2`, whereas final-milestone PRs #18–#20 have no recorded reviews, Tsion has no merged final PR listed, and no `final` tag exists yet. |
| Release | 5 | 2 | 2.5 | Development and production flavours, version `1.0.0+1`, custom app icons and Android splash screen, and `PRIVACY.md` are configured, but only debug/unsigned CI builds and an earlier pre-edit APK exist with no signed production build attached to a `final` tag yet. |
| **Total** | **100** | — | **90** | — |

## Final contributions verified so far

- Tesnim Hussien authored PR #17 for Firebase emulators and Firestore rules tests.
  Lidiya reviewed and approved it.
- Lidiya Aramde authored PR #18 for local persistence and Firebase tests and
  PR #19 for the Gemini planner. The session persistence integration test was
  added in commit `5f8eed6`.
- Ruth Zelalem authored PR #20 for GitHub Actions analyzer and test checks.
  It was merged into `main`. Ruth also reported a passing Android session
  persistence check.
- Tsion Bizuayehu (`tsion875`) helped test the app during final verification.

---

# Milestone 2 — Study Group Finder

## What works

- **Saved course filter.** Find Groups remembers the selected course after
  a full app restart. In Chrome, we selected CS3101, stopped and restarted
  the app, and confirmed that CS3101 was still selected.
- **FastAPI group discovery.** Find Groups loads groups from the REST
  backend through `GroupDiscoveryRepository`. We checked that All shows
  four sample groups and SEng3112 shows one matching group. We also checked
  the empty-results message and confirmed that Retry reloads groups after
  the server comes back online.
- **Firebase authentication and profiles.** Students can register, sign in,
  and sign out using Firebase Authentication. Their profile, selected
  courses, and availability are saved in Cloud Firestore. We checked that
  the selected course and availability came back after a full restart and
  after signing out and back in.
- **Guest screens.** Home shows a guest greeting, and Profile shows a
  sign-in prompt. Both were checked in Chrome.
- **Milestone 1 improvement.** PR #7 added widget tests for creating a
  study session and joining or leaving a session.

## Milestone 2 limitations at the time

- Study sessions used in-memory data at this milestone. PR #13 proposed
  a Firestore session repository. The final app saves and restores sessions
  in local device storage.
- FastAPI returned sample group records.
- The signed build and Android TalkBack audit were pending at the end of Milestone 2.

## Milestone 2 plan and data sources

| User story | Data source | Repository and methods | Owner |
|---|---|---|---|
| A student can reopen Find Groups and see their last selected course. | Local storage using `shared_preferences` | `CourseFilterRepository`: `loadSelectedCourse`, `saveSelectedCourse` | Ruth |
| A student can find study groups for a selected course. | FastAPI REST service | `GroupDiscoveryRepository`: `findGroups` | Lidiya |
| A student can register, sign in, and sign out. | Firebase Authentication | `AuthRepository`: `register`, `signIn`, `signOut`, `watchAccount` | Tesnim |
| A signed-in student can save and reload their profile, courses, and availability. | Cloud Firestore | `RemoteProfileRepository`: `watchProfile`, `createIfMissing`, `updateProfile` | Tesnim |
| A student can create, join, and leave a study session. | In-memory data for Milestone 2 | Session flow tests in PR #7. Firestore repository work is tracked in PR #13. | Tsion |

The REST repository maps the response to domain models using
`StudyGroupDto`. Find Groups shows loading, empty, and error states.
The Profile screen handles loading, errors, and accounts that still
need to complete their profile.

## Pull requests authored and reviewed

| Member | Authored | Reviewed |
|---|---|---|
| Lidiya Aramde (`lidu12`) | #8, #9, #14 | #7, #10, #12 |
| Ruth Zelalem (`ruthzelalem65-dotcom`) | #11 | #7, #14 |
| Tesnim Hussien (`temihuss`) | #10, #12 | #11 |
| Tsion Bizuayehu (`tsion875`) | #7, #13 (open) | #8, #9 |

[PR #14](https://github.com/lidu12/study_group_finder/pull/14) connected
Find Groups to FastAPI and fixed the guest screens. Ruth reviewed and
approved the PR before Lidiya merged it into `main`.

## Group self-score

| Rubric item | Self-score | Evidence |
|---|---:|---|
| Local persistence across restarts | 2/2 | The selected CS3101 filter came back after a full Chrome app restart. |
| REST and Firebase behind repository interfaces | 2/2 | Find Groups loaded live FastAPI results, and the signed-in profile restored saved data from Firestore. |
| Data-layer and user-flow tests | 2/2 | All 29 Flutter tests passed on a clean clone using Flutter 3.47.7. |
| README setup instructions | 1/1 | We followed the README from a clean clone and verified that Find Groups loaded from FastAPI and a student could sign in with Firebase. |

The TA assesses the individual oral check.

## One improvement before the final submission

Add an end-to-end test that signs in a demo student and verifies that
their saved profile loads.

## Final clean-clone verification

- Checked commit: `f55cd39`
- Flutter version: `3.47.7`
- Submission tag: `m2`
- Flutter tests: **29 passed**
- Flutter line coverage: **60.1% (805 of 1,340 lines)**

### `flutter pub get`

```text
Got dependencies!
31 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
```

### `flutter analyze --fatal-infos`

```text
Analyzing study_group_finder_m2_final_check...
No issues found! (ran in 11.4s)
```

### `flutter test --coverage`

```text
00:43 +29: All tests passed!
```