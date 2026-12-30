# AI Usage Disclosure

**Project: Study Group Finder**

**Milestone 1, Milestone 2 and Final Submission**

## Responsible use of AI

During the development of Study Group Finder, our team used AI tools to understand unfamiliar concepts, explore implementation approaches, review code, troubleshoot errors and assist with implementation.

We reviewed AI suggestions before using them and checked their compatibility with our project. We used automated tests, Flutter analysis and manual testing to verify our work.

The team was responsible for project planning, design decisions, implementation, integration, testing and documentation.

We avoided sharing passwords, private keys and authentication secrets with AI tools.

## Tools used

| Tool | Purpose |
|---|---|
| ChatGPT | Understanding Flutter and FastAPI concepts, reviewing code, implementation assistance, troubleshooting, testing and documentation. |
| Claude | Flutter implementation guidance, code review, Firebase integration and testing assistance. |
| Gemini (Antigravity) | Flutter architecture examples, planner structure, backend implementation guidance and testing examples. |

Exact model versions were not recorded for every interaction.

## AI-use levels

- **Level 0 — No AI:** Work completed without AI assistance.
- **Level 1 — Explain only:** AI was used to understand concepts or errors.
- **Level 2 — Review:** AI provided examples, suggestions, feedback or implementation guidance.
- **Level 3 — Draft and verify:** AI assisted with drafting code or documentation that required review and verification.

## Milestone 1 — AI usage

| Member | Files or feature | Level | AI assistance | Team contribution and verification |
|---|---|---|---|---|
| Lidiya | `lib/core/`, `lib/features/planner/` | 2–3 | Provided examples of GoRouter navigation and planner state management, including initial implementation drafts. | Configured the seven application routes, theme, sample data and corrected deprecated Flutter APIs. |
| Lidiya | `test/widget_test.dart`, `test/features/planner/` | 2 | Suggested widget and unit testing approaches. | Added navigation and planner assertions, configured `ProviderScope` and corrected test expectations. Eight tests passed at this stage. |
| Tesnim | `login_registration_screen.dart`, `profile_courses_screen.dart` | 2 | Provided examples of form validation and time selection. | Implemented login validation, department and year selection, course selection and weekly availability. Reviewed and tested PR #4. |
| Ruth | `find_groups_screen.dart` | 2 | Suggested search filtering and `ChoiceChip` layout approaches. | Implemented search, course filters, group cards, join and leave functionality, and group creation. Reviewed and tested PR #3. |
| Tsion | `create_session_screen.dart`, `session_details_screen.dart`, `home_screen.dart` | 2 | Provided examples of date and time pickers and RSVP functionality. | Implemented the Home dashboard, session creation, session details and RSVP features. Reviewed and tested PR #2. |
| Lidiya | `MILESTONE.md`, `AI_USAGE.md` | 1–2 | Reviewed documentation consistency and organization. | Recorded team contributions, pull requests, milestone evidence and actual test results. |
| Lidiya | Shared Riverpod state, repositories, models and `test/milestone_state_test.dart` | 3 | Assisted with drafting shared state, in-memory repositories, models and regression tests. | Automated analysis and all 11 tests passed. Personal review and verification were still pending when this entry was initially recorded. |

## Milestone 2 — AI usage

| Tool | Member | Files or feature | Level | AI assistance | Team contribution and verification |
|---|---|---|---|---|---|
| ChatGPT and Gemini | Lidiya | `backend/main.py`, `backend/tests/test_groups.py`, `backend/README.md` — PR #8 | 2–3 | Provided FastAPI examples and assisted with endpoint implementation and test cases. | Configured the backend environment, ran four automated tests and verified course filtering and empty responses. |
| ChatGPT and Gemini | Lidiya | Group discovery repository, REST repository, DTO and related tests — PR #9 | 2–3 | Explained HTTP requests, repository patterns and JSON mapping. Assisted with implementation and testing. | Integrated the backend with Flutter, resolved dependency issues and verified communication with FastAPI. |
| ChatGPT and Gemini | Lidiya | Group discovery provider, Find Groups, Home and Profile screens — PR #14 | 2–3 | Suggested state management, error handling and screen integration approaches. | Verified course filtering, empty results, Retry functionality, filter persistence and guest screens in Chrome. All 29 Flutter tests passed, and the analyzer reported no issues. |
| ChatGPT and Gemini | Lidiya | `README.md`, `MILESTONE.md`, `RELEASE.md`, `PRIVACY.md`, `ACCESSIBILITY.md`, `AI_USAGE.md` | 1–2 | Reviewed and organized documentation using information provided by the team. | Checked the documentation against project requirements, implementation and test results. |
| ChatGPT and Claude | Tesnim | Firebase Authentication repository, provider and authentication screens — PR #10 | 2–3 | Explained Firebase Authentication, repository patterns and error handling. Assisted with implementation and regression tests. | Configured Firebase, integrated authentication, checked correct and incorrect passwords, and verified registration, sign-in and sign-out in Chrome. |
| ChatGPT and Claude | Tesnim | Firestore profile repository and related tests — PR #12 | 2–3 | Provided guidance on Firestore, Firebase UID usage, profile persistence and testing. | Implemented profile storage, verified repository tests and confirmed that profile information was restored after restarting the application. |
| ChatGPT and Claude | Ruth | Course filter persistence and related tests — PR #11 | 2–3 | Provided examples of local storage using `shared_preferences` and assisted with implementation. | Integrated the saved course filter and verified that both a specific course and the All option were restored after restarting the application. |
| ChatGPT and Claude | Tsion | `test/session_flow_test.dart` — PR #7 | 2–3 | Suggested widget testing approaches and assisted with test cases. | Added and reviewed tests for session creation, validation, joining and leaving sessions. Ran Flutter analysis and automated tests. |

## Work completed by the team

The following activities were planned and carried out by the team, with AI guidance where necessary:

- Identified the problem addressed by Study Group Finder.
- Defined the project requirements, user stories and application screens.
- Divided responsibilities among the four team members.
- Designed the application based on the approved proposal.
- Created the GitHub repository, feature branches and pull requests.
- Reviewed team members' contributions.
- Selected realistic AAU course codes and campus meeting places.
- Configured the shared Firebase project.
- Installed dependencies and configured development environments.
- Integrated the individual features into the application.
- Ran automated tests and Flutter analysis.
- Performed manual testing in Chrome and on Android.
- Collected screenshots and project evidence.
- Reviewed documentation against the actual implementation.

## Corrections made during development

During implementation and testing, we identified and corrected several issues:

- Updated deprecated Flutter APIs.
- Added the missing `ProviderScope` in widget tests.
- Corrected planner test expectations.
- Removed obsolete demonstration authentication code.
- Corrected sample student information displayed in guest mode.
- Resolved Firebase and HTTP dependency conflicts.
- Corrected analyzer issues in the REST repository.
- Verified error handling, Retry functionality and local persistence.
- Removed unrelated generated files from feature pull requests.
- Reviewed documentation to avoid reporting functionality that had not been verified.

---

## Final submission — Lidiya Aramde (`lidu12`)

### AI-use record

| Tool | Files or task | Level | AI assistance | What I implemented, changed or checked |
|---|---|---|---|---|
| ChatGPT | Gemini API troubleshooting | 1 — Explain only | Explained API errors and backend configuration requirements. | Configured the backend and checked the planner using a sample topic. |
| ChatGPT | `backend/main.py`, `backend/study_planner.py`, `backend/requirements.txt`, `rest_planner_repository.dart`, `planner_controller.dart`, `ai_planner_screen.dart`, `rest_planner_repository_test.dart`, `AI_FEATURE.md` | 3 — Draft and verify | Assisted with the planner endpoint, Flutter integration, consent prompt and test implementation. | Configured the backend, checked the consent prompt and successfully generated a study agenda in Chrome and the signed Android application. |
| ChatGPT | `session_location_service.dart`, `create_session_screen.dart`, Android manifest and GPS dependencies | 3 — Draft and verify | Assisted with implementing Android location services, permission handling and manual location fallback. | Tested real location attachment, location timeout and session publishing after denying location permission on my phone. |
| ChatGPT | Local storage troubleshooting | 1 — Explain only | Explained possible reasons for session data disappearing after restarting the application. | Identified the persistence issue by closing and reopening the installed application. |
| ChatGPT | `lib/main.dart`, `pubspec.yaml`, `integration_test/session_persistence_test.dart`, `test_driver/integration_test.dart` | 3 — Draft and verify | Assisted with the local storage startup correction and integration test. | Verified persistence in Chrome and on Android. Created a session, force-stopped the application and confirmed that the session remained after reopening. |
| ChatGPT | Firebase registration and FastAPI deployment | 2 — Review | Provided configuration and deployment guidance. | Registered the development application in Firebase and deployed the FastAPI backend. |
| ChatGPT | `android/app/build.gradle.kts`, `.github/workflows/android-build.yml`, Android network configuration and `.env` ignore rule | 3 — Draft and verify | Assisted with Android build configuration and the APK build workflow. | Configured the release build, verified the APK signature and installed the production application on my phone. |
| ChatGPT | `README.md`, `MILESTONE.md`, `DECISIONS.md`, `USER_TEST.md`, `PRIVACY.md`, `AI_USAGE.md` | 3 — Draft and verify | Assisted with preparing documentation from the project information and test results I supplied. | Collected screenshots, recorded project decisions and reviewed the documentation against the actual implementation. |
| ChatGPT | `auth_controller.dart`, `login_registration_screen.dart`, `profile_provider.dart`, `profile_courses_screen.dart`, `sessions_provider.dart`, `create_session_screen.dart` | 3 — Draft and verify | Assisted with separating authentication, profile and session creation logic into controllers. | Checked the updated implementation using Flutter analysis, 74 unit and widget tests, and both Chrome integration test files. All passed. |
| ChatGPT | `integration_test/study_group_flows_test.dart`, `test/features/local_activity_restart_test.dart`, `test/features/planner/planner_screen_states_test.dart`, `test/accessibility_test.dart`, `ACCESSIBILITY.md` | 3 — Draft and verify | Assisted with automated tests for application flows, failed saves, planner retry and accessibility. | Verified the navigation correction, Chrome integration tests, layout, button labels and text contrast across seven routes at both tested screen widths. |

### Problem found during verification

During Android testing, I noticed that a published session disappeared after closing and reopening the application.

The problem was caused by a missing connection between application startup and local storage. After correcting the startup configuration, I tested the application again in Chrome and on my Android phone.

The session was successfully restored after restarting the application.

---

## Final submission — Tesnim Hussien (`temihuss`)

### AI-use record

| Tool | Files or task | Level | AI assistance | What I implemented, changed or checked |
|---|---|---|---|---|
| ChatGPT | Login and profile screens, form validation, course selection and availability — PR #4 | 2 — Review | Provided Flutter examples and validation guidance. | Implemented the login and profile screens and their form functionality. |
| Claude and ChatGPT | Firebase Authentication and Firestore integration — PRs #10 and #12 | 3 — Draft and verify | Assisted with authentication, repository integration and profile storage implementation. | Configured Firebase, connected authentication and implemented storage for student profiles, courses and availability. Verified authentication and profile persistence in Chrome. |
| Claude | Firebase emulators and Firestore profile rules — PR #17 | 2 — Review | Provided configuration guidance and suggested test cases. | Set up the local Firebase emulator configuration and added tests for Firestore profile rules. |
| ChatGPT | `lib/main.dart`, `firebase.json`, `rules-tests/profiles.test.mjs` and development instructions | 3 — Draft and verify | Assisted with drafting emulator initialization, configuration and Firestore rules tests. | Added the emulator configuration and test files. Full emulator verification was pending when this work was initially recorded because npm installation stalled and Java was unavailable. |

### Problem found during verification

No additional problems were reported in the completed authentication and profile testing.

The initial Firebase emulator verification was affected by development environment limitations. A successful emulator test result is not claimed without confirmed execution.

---

## Final submission — Ruth Zelalem (`ruthzelalem65-dotcom`)

### AI-use record

| Tool | Files or task | Level | AI assistance | What I implemented, changed or checked |
|---|---|---|---|---|
| Claude and ChatGPT | Find Groups, search, course filters, group cards and group details — PR #3 | 3 — Draft and verify | Assisted with the group discovery interface and filtering implementation. | Implemented and reviewed the Find Groups features. |
| ChatGPT | Course filter persistence — PR #11 | 1 — Explain only | Explained how local storage can save and restore a selected course filter. | Implemented and verified course filter persistence after restarting the application. |
| Claude | GitHub Actions workflow — PR #20 | 2 — Review | Suggested workflow configuration for Flutter analysis, testing and coverage. | Added the automated analysis and testing workflow. |
| ChatGPT | `pubspec.yaml`, `pubspec.lock`, `integration_test/session_persistence_test.dart`, `README.md` | 3 — Draft and verify | Assisted with the Android session persistence integration test, dependency configuration, test documentation and environment troubleshooting. | Ran `dart format integration_test/session_persistence_test.dart` with no changes needed. Ran `flutter analyze --fatal-infos` with no issues found. All 39 tests passed using `flutter test --coverage test`. The Android integration test was also completed successfully. |

### Problem found during verification

Initially, the Android integration test could not run because Gradle failed to download its distribution due to network errors.

The issue was resolved, and the Android integration test ran successfully. Flutter analysis reported no issues, and all 39 automated tests passed.

---

## Final submission — Tsion Bizuayehu (`tsion875`)

### AI-use record

| Tool | Files or task | Level | AI assistance | What I implemented, changed or checked |
|---|---|---|---|---|
| Claude and ChatGPT | Home dashboard, Create Session, Session Details and RSVP — PR #2 | 3 — Draft and verify | Assisted with session management screens and RSVP implementation. | Implemented and reviewed the Home dashboard, session creation and session details features. |
| ChatGPT | Session creation, joining and leaving tests — PR #7 | 2 — Review | Suggested test cases and widget testing approaches. | Added tests for creating, joining and leaving sessions and checked their results. |
| Claude | Firestore session repository — PR #13 | 3 — Draft and verify | Assisted with drafting the Firestore session repository. | Submitted the repository implementation. The pull request remains open and is not included in the merged implementation. |

### Problem found during verification

Testing of the completed session features was successful, and no problems were reported.

---

## Individual declaration

Each team member is responsible for understanding, reviewing and explaining their contribution to the project.

| Name | Work I wrote or reviewed and can explain | No passwords or private keys shared with AI | Signature |
|---|---|---|---|
| Lidiya Aramde | Project navigation, Study Planner, FastAPI backend, REST integration, local persistence, Android location, release configuration, testing and documentation. | Yes | Lidiya Aramde |
| Tesnim Hussien | Login, registration, profile, Firebase Authentication, Firestore profile storage and Firebase emulator configuration. | Yes | Tesnim Hussien |
| Ruth Zelalem | Find Groups, search, course filters, filter persistence, GitHub Actions and session persistence integration testing. | Yes | Ruth Zelalem |
| Tsion Bizuayehu | Home dashboard, session creation, session details, RSVP functionality and session tests. | Yes | Tsion Bizuayehu |

Each member must personally confirm their declaration, AI-use levels and signature before final submission.

## Conclusion

AI tools supported our learning and development throughout the project. They helped us understand concepts, explore implementation approaches, review code, troubleshoot problems and prepare tests and documentation.

Our team remained responsible for the project requirements, implementation decisions, feature integration, corrections and verification. We checked the application using Flutter analysis, automated tests and manual testing.

Only confirmed testing results are reported as successful. Any incomplete verification or unmerged implementation is identified separately.

## Final fixes, 30 December 2026

| Member | Tool | Files | Level | AI assistance | What I checked |
|---|---|---|---|---|---|
| Lidiya Aramde | Gemini (Antigravity) | Home, Find Groups, Session Details and Create Session screens; group and session controllers, providers and models; related unit, widget and integration tests; `MILESTONE.md`; `RELEASE.md` | 2 | Added screen states, moved logic out of widgets, added past-session handling and group name validation, wrote tests and updated documents | Ran the app, tested future and past session times, ran both integration test files and the Firestore rules tests |
| Team working tree [Pending member review] | Gemini (Antigravity) | `groups_provider.dart`, `home_controller.dart`, `home_screen.dart`, `student_profile.dart`, `profile_controller.dart`, `profile_courses_screen.dart`, `complete_profile_dialog.dart`, `study_session.dart`, `create_session_controller.dart`, `create_session_screen.dart`, `study_plan.dart`, `planner_controller.dart`, `ai_planner_screen.dart`, `auth_repository.dart`, `login_registration_screen.dart`, `home_controller_test.dart`, `screen_states_test.dart`, `profile_controller_test.dart`, `create_session_controller_test.dart`, `planner_controller_test.dart`, `login_registration_test.dart`, `AndroidManifest.xml`, `launch_background.xml` (`drawable` & `drawable-v21`), `splash_logo.png`, `mipmap-*/ic_launcher.png`, `web/index.html`, `web/manifest.json`, `web/favicon.png`, `web/icons/Icon*.png`, `MILESTONE.md`, `RELEASE.md`, `AI_USAGE.md` | 3 — Draft and verify | Added `myStudyGroupsAsyncProvider` loading/error states on Home, extracted domain rules/constants and Riverpod controllers out of `ProfileCoursesScreen`, `CreateSessionScreen`, `AiPlannerScreen`, and `LoginRegistrationScreen`, added controller/domain tests, generated custom launcher icons and Android splash assets, and updated documentation | Verified `flutter analyze --fatal-infos` (0 issues), `flutter test --coverage` (124 tests passed, 83.6% line coverage), `backend/tests` (4/4 passed), and visually inspected generated icon PNGs; team member confirmation pending before commit |

Verified errors caught and fixed during these edits:
1. The app previously accepted past session start times. After adding `validateFutureSessionStart`, tests confirmed past times are rejected.
2. `profile_controller_test.dart` initially failed on `toggleCourse` because `_FakeRemoteProfileRepository.updateProfile` did not apply changes or broadcast updated profiles to `watchProfile`; fixed the fake repository stream and re-ran to green.
3. `flutter analyze` caught an unused `auth_controller.dart` import in `profile_courses_screen.dart` and missing `_memberGroup` in `screen_states_test.dart`; resolved both before re-running tests.
4. Visual inspection of the initial generated `ic_launcher.png` showed the center shoulder arc overlapping the amber emblem and open-book edge; adjusted coordinates and regenerated all Android and Web PNG assets cleanly.