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
| `lib/features/auth/presentation/screens/login_registration_screen.dart`, `lib/features/profile/presentation/screens/profile_courses_screen.dart` | Tesnim | 3 (Draft, adapt & verify) | ChatGPT helped adapt the login, registration, and profile actions to the Firebase repository | Connected registration and sign-in to Firebase, added user-friendly authentication errors, and connected profile sign-out to Firebase. Profile details remain in memory for this milestone. | Ran `flutter analyze --fatal-infos` and automated tests |
| `lib/main.dart` and Firebase setup | Tesnim | 2 (Guidance & adapt) | ChatGPT guided Firebase initialization and the FlutterFire configuration workflow | Initialized Firebase before the app starts. Used Firebase Console, Firebase CLI, and FlutterFire CLI to configure the shared Firebase project and generate platform configuration files for Android and Web. | Ran Flutter analysis. Successfully registered a test account and confirmed it appeared in Firebase Console. Live sign-in and sign-out testing remains pending. |
| `test/features/auth/login_registration_test.dart`, `test/milestone_state_test.dart` | Tesnim | 3 (Draft, adapt & verify) | ChatGPT helped draft a regression test for failed sign-in and adapt the existing milestone tests to the new authentication provider | Added a widget test using a fake authentication repository to verify that a failed sign-in displays an error and keeps the login screen visible. Removed the obsolete demo authentication test. | Authentication widget test passed; full suite passed (12 tests); `flutter analyze --fatal-infos` reported no issues |

## Which tasks did we do without an assistant first?

- **Project & Proposal Design:** Defined the AAU Study Group Finder problem, potential user interview, 7 user stories, and 7-screen flow in `PROPOSAL.md`.
- **Repository & Team Workflow:** Created the GitHub repository, `project.yaml`, `proposal` tag, feature branches, Pull Requests, and peer reviews across all 4 members.
- **AAU Domain Data & Verification:** Defined realistic AAU course codes, student IDs, and 4 Kilo Campus meeting places in `MockSeeds`, and verified merges with `flutter analyze --fatal-infos` and `flutter test`.
- **Firebase Project Setup:** Used the Firebase Console to configure the shared project and enable Email/Password authentication. Used Firebase CLI and FlutterFire CLI to connect the Flutter application. AI provided guidance, but the configuration and account setup were performed by the team.

## Problems found in AI output

- Lidiya caught and fixed deprecated Flutter 3.27+ APIs (`CardThemeData`, `withValues`, `initialValue`), added a missing `ProviderScope` in `widget_test.dart`, corrected the initial-state assertion in `planner_controller_test.dart`, and updated `MILESTONE.md` so it accurately describes the handwritten models and `StateNotifier` controller.
- During the Firebase Authentication work, the old demo authentication model and implementation were no longer needed. Tesnim checked for references before removing the obsolete demo model files.
- The new authentication implementation was checked with automated tests and Flutter analysis. Firebase registration was also verified by confirming that a test account appeared in the Firebase Console. Live sign-in and sign-out testing remains to be completed before final sign-off.

## Individual declaration

| Name | I wrote or reviewed and can explain these files | I did not enter passwords, private keys, or authentication secrets into an AI tool (yes / no) | Signature |
|---|---|---|---|
| Lidiya Aramde | `lib/main.dart`, `app_router.dart`, `scaffold_with_navbar.dart`, `lib/features/planner/`, `test/` | Yes — to be confirmed by Lidiya | Lidiya Aramde |
| Tesnim Hussien | `login_registration_screen.dart`, `profile_courses_screen.dart`, Firebase authentication repository, provider, Firebase initialization, and authentication tests | Yes | Tesnim Hussien |
| Ruth Zelalem | `find_groups_screen.dart` | Yes — to be confirmed by Ruth | Ruth Zelalem |
| Tsion Bizuayehu | `create_session_screen.dart`, `session_details_screen.dart`, `home_screen.dart` | Yes — to be confirmed by Tsion | Tsion Bizuayehu |

Each team member should personally confirm their declaration and signature before final submission.

Confirmations recorded on 27 November 2026 for Milestone 1. Milestone 2 authentication update: 13 December 2026.