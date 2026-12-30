# Final submission — Study Group Finder

## What works

- Firebase sign-in and the signed-in student's profile.
- Find Groups using the hosted FastAPI backend.
- Study session creation and local persistence after closing and reopening the app.
- Android device location, with a typed meeting place when permission is denied or location times out.
- AI Planner with consent and agenda generation through FastAPI and Gemini.

## Verification so far

- Signed production APK installed and opened on an Android phone.
- On the phone, sign-in, Find Groups, location attachment, manual meeting place,
  and AI agenda generation were checked.
- After installing the persistence fix, a newly published session was still
  visible after force-stopping and reopening the Android app.
- Flutter analyzer found no issues. All 71 unit and widget tests passed,
  with 74.9% line coverage (1,175 of 1,568 lines).
- Five Chrome integration scenarios passed for registration, sign-in and
  saved courses, group filtering, RSVP, and AI consent and agenda generation.
  The separate session persistence integration test also passed in Chrome.
- The latest tests cover planner retry after a server rejection and local
  group and session saves that fail and then succeed on retry.
- All seven main routes passed the automated layout, button-label, and
  text-contrast checks at 360 px and 900 px in the states tested.



## What is still unfinished for the final submission

- The FastAPI group endpoint uses sample records.
- The APK for the final commit needs signing, a phone check, and upload
  to the GitHub Release. The workflow for the final tag is pending.
- Android TalkBack and 200% text still need a separate device check.
  See [ACCESSIBILITY.md](ACCESSIBILITY.md) and [RELEASE.md](RELEASE.md).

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