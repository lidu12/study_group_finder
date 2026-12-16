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

## What is still unfinished

- The study session screens use in-memory data. PR #13 adds a Firestore
  session repository, and the session screens still need to be connected
  to it.
- The FastAPI group endpoint uses sample records.
- The signed production build and Android TalkBack audit are pending.
  See `RELEASE.md` and `ACCESSIBILITY.md` for the first-pass checklists.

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
| Data-layer and user-flow tests | 2/2, pending final verification | A clean copy of the Find Groups branch passed 29 Flutter tests and 4 FastAPI tests. Replace this with the final results after verification. |
| README setup instructions | [Score]/1 | [Confirm that a teammate followed the README from a clean clone and record the result.] |

The TA assesses the individual oral check.

## One improvement before the final submission

Add an end-to-end test that signs in a demo student and verifies that
their saved profile loads.

## Final clean-clone verification

- Flutter version: `3.47.7`
- Final commit: [fill in before tagging]
- README setup check: [record the result]
- `flutter pub get`: [paste output]
- `flutter analyze --fatal-infos`: [paste output]
- `flutter test --coverage`: [paste output and final coverage summary]

The pre-merge verification of the Find Groups branch passed 29 Flutter
tests with 60.1% line coverage. The results above must come from the
final submission commit.