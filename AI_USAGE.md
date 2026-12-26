# AI usage disclosure

Study Group Finder — Milestone 1 and Milestone 2 (Firebase Authentication PR 1)

## Responsible use of AI

Our team used AI tools as development assistants to improve productivity, understand unfamiliar concepts, explore implementation patterns, and identify possible issues.

We did not treat AI-generated output as automatically correct. Suggestions were reviewed, adapted to the existing project structure, and checked using Flutter analysis and automated tests. We remained responsible for our implementation choices, integration, and verification.

AI was used to support learning and development, not to replace team collaboration, independent judgment, or understanding of the code.

We avoided sharing passwords, private authentication credentials, private keys, and other authentication secrets with AI tools. Firebase configuration was performed using the Firebase Console and FlutterFire CLI.

## Tools used

| Tool | Version / model | Used for |
|---|---|---|
| Antigravity | Gemini | Assisted with Flutter architecture boilerplate, planner structure, and test examples |
| ChatGPT and Claude | Web assistants (Tesnim, Ruth, Tsion) | Explaining Flutter widgets, form validation, search filters, date/time picker patterns, and implementation guidance |
| OpenAI Codex | Codex | Auditing `MILESTONE.md` against the tagged commit and verifying Flutter check outputs |
| ChatGPT | GPT-6 | Guiding Firebase Authentication setup, explaining repository/provider patterns, drafting authentication implementation and regression tests, and troubleshooting Flutter commands |

## What was generated and where

| File / function | Member | AI-use level | What the tool helped with | What we wrote and changed | How we verified it |
|---|---|---|---|---|---|
| `lib/core/`, `lib/features/planner/` | Lidiya | 2–3 (Boilerplate & verify) | Initial GoRouter shell and planner state structure | Configured all 7 proposal routes, theme colors, `MockSeeds`, and fixed deprecated APIs (`CardThemeData`, `withValues`, `initialValue`) | Ran `flutter analyze --fatal-infos` (0 issues) and `flutter test` |
| `test/widget_test.dart`, `test/features/planner/` | Lidiya | 2 (Examples & adapt) | Example widget and unit test structure | Wrote assertions for Home/Planner/Find Groups navigation and `PlannerController`, added `ProviderScope`, and fixed initial-state assertion | Ran `flutter test` (8 passing tests) |
| `login_registration_screen.dart`, `profile_courses_screen.dart` | Tesnim | 2 (Patterns & adapt) | `Form` validation and `showTimePicker` bottom sheet examples | Implemented AAU email/ID (`UGR/2799/16`) validation, department/year dropdowns, course chips, and weekly availability UI | Ran `flutter test` locally and reviewed via PR #4 |
| `find_groups_screen.dart` | Ruth | 2 (Patterns & adapt) | Search filtering and `ChoiceChip` layout examples | Connected real-time search, AAU course filters (`SEng3112`, `CS3101`), join/leave state, and create-group dialog | Ran `flutter test` locally and reviewed via PR #3 |
| `create_session_screen.dart`, `session_details_screen.dart` | Tsion | 2 (Patterns & adapt) | `showDatePicker`/`showTimePicker` and RSVP button examples | Built session creation, AAU 4 Kilo Campus GPS simulation (`9.0353° N, 38.7628° E`), and `/sessions/:id` RSVP roster | Ran `flutter test` locally and reviewed via PR #2 |
| `MILESTONE.md`, `AI_USAGE.md` | Lidiya | 1–2 (Audit & polish) | Audited report consistency against the tagged commit | Documented team contributions, PR review matrix, self-scores, and pasted actual analyzer/test outputs | Verified paths, git tags, and command outputs locally |
| New or changed model, repository, provider, and screen code under `lib/features/`, plus `test/milestone_state_test.dart` and Freezed-related files | Lidiya | 3 (Draft and verify) | Codex drafted shared Riverpod state, in-memory repositories, model code, and regression tests | Human edits and review pending | Codex ran the analyzer and all 11 tests successfully. Lidiya to record her own checks before sign-off |
| `lib/features/auth/domain/auth_repository.dart`, `lib/features/auth/data/firebase_auth_repository.dart`, `lib/features/auth/presentation/auth_provider.dart` | Tesnim | 3 (Draft, adapt & verify) | ChatGPT explained the authentication repository pattern, Firebase email/password methods, error handling, and exposing the authenticated account through Riverpod | Integrated the Firebase authentication repository and provider. The account model exposes the Firebase UID and email. | Ran `flutter analyze --fatal-infos` and the full Flutter test suite successfully |
| `lib/features/auth/presentation/screens/login_registration_screen.dart`, `lib/features/profile/presentation/screens/profile_courses_screen.dart` | Tesnim | 3 (Draft, adapt & verify) | ChatGPT helped adapt the login, registration, and profile actions to the Firebase repository | Connected registration and sign-in to Firebase, added user-friendly authentication errors, and connected profile sign-out to Firebase. PR #12 later added Firestore storage for student profiles. | Ran `flutter analyze --fatal-infos` and automated tests |
| `lib/main.dart` and Firebase setup | Tesnim | 2 (Guidance & adapt) | ChatGPT guided Firebase initialization and the FlutterFire configuration workflow | Initialized Firebase before the app starts. Used Firebase Console, Firebase CLI, and FlutterFire CLI to configure the shared Firebase project and generate platform configuration files for Android and Web. | Ran Flutter analysis. Successfully registered a test account and confirmed it appeared in Firebase Console. Tesnim verified sign-in and sign-out in Chrome. |
| `test/features/auth/login_registration_test.dart`, `test/milestone_state_test.dart` | Tesnim | 3 (Draft, adapt & verify) | ChatGPT helped draft a regression test for failed sign-in and adapt the existing milestone tests to the new authentication provider | Added a widget test using a fake authentication repository to verify that a failed sign-in displays an error and keeps the login screen visible. Removed the obsolete demo authentication test. | Authentication widget test passed; full suite passed (12 tests); `flutter analyze --fatal-infos` reported no issues |

## Which tasks did we do without an assistant first?

- **Project & Proposal Design:** Defined the AAU Study Group Finder problem, potential user interview, 7 user stories, and 7-screen flow in `PROPOSAL.md`.
- **Repository & Team Workflow:** Created the GitHub repository, `project.yaml`, `proposal` tag, feature branches, Pull Requests, and peer reviews across all 4 members.
- **AAU Domain Data & Verification:** Defined realistic AAU course codes, student IDs, and 4 Kilo Campus meeting places in `MockSeeds`, and verified merges with `flutter analyze --fatal-infos` and `flutter test`.
- **Firebase Project Setup:** Used the Firebase Console to configure the shared project and enable Email/Password authentication. Used Firebase CLI and FlutterFire CLI to connect the Flutter application. AI provided guidance, but the configuration and account setup were performed by the team.

## Problems found in AI output

- Lidiya caught and fixed deprecated Flutter 3.27+ APIs (`CardThemeData`, `withValues`, `initialValue`), added a missing `ProviderScope` in `widget_test.dart`, corrected the initial-state assertion in `planner_controller_test.dart`, and updated `MILESTONE.md` so it accurately describes the handwritten models and `StateNotifier` controller.
- During the Firebase Authentication work, the old demo authentication model and implementation were no longer needed. Tesnim checked for references before removing the obsolete demo model files.
- The new authentication implementation was checked with automated tests and Flutter analysis. Firebase registration was also verified by confirming that a test account appeared in the Firebase Console. We verified sign-in, sign-out, and profile persistence in Chrome.

## Individual declaration

| Name | I wrote or reviewed and can explain these files | I did not enter passwords, private keys, or authentication secrets into an AI tool (yes / no) | Signature |
|---|---|---|---|
| Lidiya Aramde | `lib/main.dart`, `app_router.dart`, `scaffold_with_navbar.dart`, `lib/features/planner/`, `test/` | Yes — to be confirmed by Lidiya | Lidiya Aramde |
| Tesnim Hussien | `login_registration_screen.dart`, `profile_courses_screen.dart`, Firebase authentication repository, provider, Firebase initialization, and authentication tests | Yes | Tesnim Hussien |
| Ruth Zelalem | `find_groups_screen.dart` | Yes — to be confirmed by Ruth | Ruth Zelalem |
| Tsion Bizuayehu | `create_session_screen.dart`, `session_details_screen.dart`, `home_screen.dart` | Yes — to be confirmed by Tsion | Tsion Bizuayehu |

Each team member should personally confirm their declaration and signature before final submission.

Confirmations recorded on 27 November 2026 for Milestone 1. Milestone 2 authentication update: 13 December 2026.


## Milestone 2 — AI usage

### Tools and files

| Tool | Member | File or feature | AI-use level | What the assistant helped with | What the team verified |
|---|---|---|---|---|---|
| ChatGPT and Gemini | Lidiya | `backend/main.py`, `backend/tests/test_groups.py`, `backend/README.md` — PR #8 | 2–3 — Patterns, draft and verify | Provided FastAPI implementation patterns, endpoint examples, and assistance with drafting the API and test cases. | Set up the backend environment, ran all four automated tests, and verified group filtering and empty responses in Chrome. |
| ChatGPT and Gemini | Lidiya | `lib/features/groups/domain/group_discovery_repository.dart`, `lib/features/groups/data/rest_group_discovery_repository.dart`, `lib/features/groups/data/study_group_dto.dart`, and corresponding tests in `test/features/groups/` — PR #9 | 2–3 — Patterns, draft and verify | Explained repository patterns, HTTP requests, and JSON mapping. Assisted with implementation drafts, test cases, and troubleshooting. | Integrated the implementation into the existing project, resolved dependency conflicts, ran automated tests, and verified live communication with FastAPI during screen integration. |
| ChatGPT and Gemini | Lidiya | `lib/features/groups/presentation/group_discovery_provider.dart`, `lib/features/groups/presentation/screens/find_groups_screen.dart`, `lib/features/groups/presentation/screens/home_screen.dart`, `lib/features/profile/presentation/screens/profile_courses_screen.dart`, `test/widget_test.dart` | 2–3 — Patterns, draft and verify | Suggested integration approaches and assisted with implementation, state management, error handling, guest display corrections, and testing. | Verified course filtering, empty results, Retry functionality, filter persistence after restart, and guest screens in Chrome. The analyzer reported no issues, and all 29 Flutter tests passed on a fresh copy of the branch. |
| ChatGPT and Gemini | Lidiya | `README.md`, `MILESTONE.md`, `RELEASE.md`, `PRIVACY.md`, `ACCESSIBILITY.md`, `AI_USAGE.md` | 1–2 — Review and polish | Assisted with organizing, formatting, and improving the clarity of information, ideas, implementation details, and test results supplied by the team. | The team provided the project decisions, contributions, verification results, and milestone evidence. Reviewed the documentation against the instructor's requirements and actual implementation. Untested items are marked as pending. |
| ChatGPT and Claude | Tesnim | Firebase Authentication files and related tests — PR #10 | 2–3 — Patterns, draft and verify | Provided guidance on Firebase Authentication, repository patterns, Riverpod integration, authentication errors, and regression test drafts. | Configured Firebase, integrated authentication functionality, checked correct and incorrect passwords, and verified sign-out in Chrome. |
| ChatGPT and Claude | Tesnim | Firestore profile work and related tests — PR #12 | 2–3 — Patterns, draft and verify | Provided guidance on Firestore repository patterns, profile persistence, Firebase UID usage, and testing. | Implemented and verified profile persistence in Chrome. Firestore repository tests passed, and the team verified that the signed-in profile reloads after restarting the application. |
| ChatGPT and Claude | Ruth | Saved course filter, local persistence repository, and related tests — PR #11 | 2–3 — Patterns, draft and verify | Provided examples and implementation assistance for local persistence using `shared_preferences`, repository patterns, and automated testing. | Integrated the saved course filter into the application, ran the analyzer and tests, and verified that both a specific course and All were restored after restarting the application. |
| ChatGPT and Claude | Tsion | `test/session_flow_test.dart` — PR #7 | 2–3 — Patterns, draft and verify | Provided widget testing examples and assisted with drafting test cases for session creation, validation, and joining or leaving sessions. | Reviewed and integrated the tests, ran them locally, and posted successful analyzer and test results. |

Exact AI model versions are not recorded where they have not been confirmed.

### Explanation of AI-use levels

- **Level 0 — No AI**
- **Level 1 — Explain only**
- **Level 2 — Review**
- **Level 3 — Draft and verify**

### Work we did ourselves first

- Identified the project requirements and selected Find Groups and the signed-in student profile as the remote data stories for Milestone 2.
- Planned the implementation and divided responsibilities among the four team members.
- Made project design decisions based on our proposal and existing Milestone 1 implementation.
- Configured the shared Firebase project using Firebase Console and FlutterFire CLI.
- Created demonstration accounts and verified authentication and profile persistence.
- Managed Git branches, commits, pull requests, and peer reviews.
- Installed dependencies and configured the local development environments.
- Integrated individual contributions into the existing application.
- Ran automated tests, Flutter analysis, and manual verification in Chrome.
- Collected project information, implementation details, team contributions, test results, and milestone evidence before using AI to help organize the documentation.

### Corrections made during verification

- Checked the login form implementation and confirmed that the AAU email address was a placeholder rather than a required email domain.
- Identified incorrect sample student information displayed in guest mode and corrected the Home and Profile screens.
- Resolved analyzer issues related to initializing formals in the Flutter REST repository.
- Resolved dependency conflicts while preserving both Firebase and HTTP dependencies.
- Distinguished automated tests using fake repositories from manual verification using live services.
- Verified course filtering, empty responses, error handling, Retry functionality, and local persistence.
- Excluded unrelated generated desktop Flutter files from feature pull requests.
- Reviewed documentation against actual implementation and test results to avoid reporting unverified functionality.

### Milestone 2 individual declarations

Each team member is responsible for understanding, reviewing, explaining, and verifying their contributions. AI tools were used as development and learning assistants, while the team remained responsible for implementation decisions, integration, testing, and submission.

| Name | Work I wrote or reviewed and can explain | I entered no passwords, keys, or personal data into an AI tool (yes/no) | Signature and date |
|---|---|---|---|
| Lidiya Aramde | FastAPI backend, Flutter REST repository, DTO mapping, Find Groups integration, guest display fixes, documentation, and related tests | yes | Lidiya Aramde — 16 December 2026 |
| Tesnim Hussien | Firebase Authentication, Firestore profile repository, Firebase configuration, and related tests | yes | Tesnim Hussien — 16 December 2026 |
| Ruth Zelalem | Saved course filter, local persistence repository, related tests, and session test review | yes | Ruth Zelalem — 16 December 2026 |
| Tsion Bizuayehu | Session widget tests, session creation and RSVP behavior, and review of the FastAPI and Flutter REST work | yes| Tsion Bizuayehu — 16 December 2026 |
Each team member must personally confirm their declaration, AI-use level, and typed signature before final submission.
## Final Firebase emulator assignment — AI usage

OpenAI Codex assisted with adapting `lib/main.dart` to select the local Auth and Firestore emulators for development and flagged web runs, adding the `firebase.json` emulator configuration, drafting `rules-tests/profiles.test.mjs` against the existing `firestore.rules`, and updating the development instructions. The AI-drafted initialization and test code were adopted. Verification performed for this change is recorded only after commands are actually run; the initial npm dependency installation stalled, Java is unavailable, and Flutter verification had not completed at the time this entry was written. No emulator test result or Chrome manual verification is claimed.

**Lidiya - **Levels 1–2:** Used ChatGPT to understand Gemini integration and troubleshoot API errors.
- **Level 3:** Used ChatGPT to assist with drafting the planner implementation and tests. I verified the generated study plan in Chrome and checked the implementation by running the Flutter analyzer and tests.
