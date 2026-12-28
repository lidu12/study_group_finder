# Privacy and data safety — Study Group Finder

This document describes the Milestone 2 version of Study Group Finder,
a student project for Addis Ababa University. For privacy questions,
contact lidiyurr@gmail.com.

## What information the app uses

- **Account information.** Firebase Authentication uses your email and
  password to register and sign you in. The app uses your Firebase user ID
  to find your profile. The Firestore profile does not contain your password.
- **Student profile.** Firestore stores your name, email, student ID,
  department, year of study, selected courses, and availability. The app
  uses these details to display and restore your profile.
- **Find Groups.** When you select a course filter, the app sends the
  course code to the local FastAPI server to request matching sample
  groups. The endpoint does not save your selection in a database.
  The app remembers your last filter in local browser or device storage.
- **Location.** The Milestone 2 session demo uses sample campus
  coordinates.

## Where information is stored and who can see it

Firebase Authentication manages login accounts. Cloud Firestore stores
saved profiles. Firestore rules restrict access from the app to the
signed-in owner of each profile. Authorized project administrators
can access project data through the Firebase Console.

The saved Find Groups filter is kept on the device or in the browser
using SharedPreferences. FastAPI uses a fixed set of sample groups.

Joined group records, locally created groups and sessions, and RSVP
details are stored on this device or browser. This includes display
names attached to local groups and sessions. The app keeps separate
local records for guest use and each signed-in account. Clear the
app or browser site data to remove these records.

## Information sent without being saved in a database

The selected course code is sent to FastAPI for filtering. The endpoint
does not write it to a database. Local development server logs may show
the request URL.
When you confirm the AI Study Planner prompt, the app sends your study
topic, goal, and available study time to the project's FastAPI server.
The server sends those inputs to Google Gemini to generate a plan.
Please leave personal information out of these fields.

## Deletion and updates

In-app account and profile deletion are pending. To request deletion of
a demo account and its Firestore profile, contact the team using the
email above. The team has not set a response timeframe yet. You can
remove the saved course filter by clearing the app or browser site data.

The team will publish changes to this policy in `PRIVACY.md`.

## Data-safety table

| Information | Leaves the device? | Why | Service or storage | Optional? | Connection | How to delete |
|---|---|---|---|---|---|---|
| Email, password, and Firebase UID | Yes | Register and sign in | Firebase Authentication | Required for an account. Guest browsing is available. | HTTPS | Contact the team to request account deletion. |
| Name, email, student ID, department, and study year | Yes | Save and display the student profile | Cloud Firestore | Required for completing a registered student's profile. | HTTPS | Contact the team to request profile deletion. |
| Selected courses and availability | Yes | Restore profile preferences after reopening the app | Cloud Firestore | Students choose which courses and times to add. | HTTPS | Deselect courses or remove availability in Profile. |
| Course code sent to FastAPI | Yes | Filter sample groups | Local FastAPI server | Yes | Local HTTP in development | The endpoint does not persist the selection. |
| Last selected Find Groups filter | No | Restore the selected filter after restart | SharedPreferences | Yes | Stored locally | Clear app or browser site data. |
| Joined and created groups, created sessions, and RSVPs | Local storage for these actions | Restore activity after restart | SharedPreferences, separated by account | Yes | Stored locally | Clear app or browser site data. |

## Where to find this in the code

- Firebase account handling: `lib/features/auth/data/firebase_auth_repository.dart`
- Firestore profile storage: `lib/features/profile/data/firestore_profile_repository.dart`
- Profile access rules: `firestore.rules`
- FastAPI requests: `lib/features/groups/data/rest_group_discovery_repository.dart`
- Local groups and sessions: `lib/core/storage/local_activity_storage.dart`
- Saved course filter: `lib/features/groups/data/shared_preferences_course_filter_repository.dart`

## Permissions

| Permission | Used for | Data it provides |
|---|---|---|
| `INTERNET` in Android debug and profile builds | Connect to Firebase and the API during development and testing. | Network access. |

The production Android manifest and data-safety table will be reviewed
again before the final signed release.