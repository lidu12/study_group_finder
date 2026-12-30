# Accessibility audit — Study Group Finder

## Final automated check

On 30 December 2026, `test/accessibility_test.dart` passed 14 checks using
Flutter 3.47.7. It opened Home, Find Groups, AI Planner, guest Profile,
Login, Create Session, and Session Details at both 360 px and 900 px.
Each route passed the layout, tappable-label, and text-contrast checks
for the displayed test state.

We added labels to the notification, clear-search, create-group, password
visibility, and availability close controls. We fixed wrapping on narrow
screens and darkened low-contrast text. Android TalkBack, 200% text scaling,
and signed-in profile dialogs still need a separate device check.

### Physical Android phone check

we tested the signed production APK built from commit `481e525`.

| Screen | TalkBack check | Largest font size check |
|---|---|---|
| Find Groups | Navigated the screen and used the course filter and group list. | The screen remained usable with no cut-off text observed. |
| Create Session | Navigated the form and reached the publish control. | The form remained usable with no cut-off text observed. |

## Milestone 2 first pass

- Environment checked: Chrome on Windows.
- Screens reviewed: Find Groups and Profile.
- Android device and TalkBack audit: pending.

| Screen | Check | First-pass result | Follow-up |
|---|---|---|---|
| Find Groups | Search, empty results, and error feedback | Verified thata search with no matches and a server error show different messages. Retry worked when the backend came back online. | Check that TalkBack announces both states and can reach Retry. |
| Find Groups | Course filter selection | Verified that the selected course was restored after restarting the app. | Check that TalkBack announces selected and unselected chips. |
| Profile | Guest and signed-in states | Verified that guests see a Sign In prompt and signed-in students can see their saved profile. | Check the reading order and focus on the Sign In button. |
| Both screens | Touch targets and contrast | Pending measurement. | Measure target sizes and verify contrast on Android. |
| Both screens | 200% text and use of colour | Pending Android checks. | Check for clipped text and verify that important states are understandable through labels and indicators. |

## Automated checks

Widget tests cover app navigation, the Find Groups empty state, and the
guest Profile prompt. Dedicated accessibility guideline tests are pending.

## Android findings

Record the device, Android version, TalkBack findings, severity, fixes,
and retest results here after checking both screens on Android.