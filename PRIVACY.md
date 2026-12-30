# Privacy and data safety — Study Group Finder

Study Group Finder is a student project for Addis Ababa University.
For privacy questions or account deletion requests, contact lidiyurr@gmail.com.

## How the app uses your data

Firebase Authentication manages sign-in. Cloud Firestore stores student
profiles. Firestore rules restrict app access to the account that owns
each profile. Authorized project administrators can access project
data through the Firebase Console.

On Android, **Use my location** asks for location permission and can
attach your phone's coordinates to a study session. The coordinates stay
in local session storage. You can remove them before publishing or type
a meeting place instead.

If you agree to the AI Planner prompt, the app sends your topic, goal,
and available study time to FastAPI. FastAPI sends those inputs to Google
Gemini to generate an agenda. Keep personal information out of these fields.

## Data-safety table

| Information | Leaves the device? | Purpose and storage | Optional? | How to remove it |
|---|---|---|---|---|
| Email, password, and account ID | Yes, via HTTPS | Firebase Authentication registers and signs in users. | Needed for an account. Guest use is available. | Contact the team to request account deletion. |
| Profile details, courses, and availability | Yes, via HTTPS | Cloud Firestore saves the student profile. | Course and availability selections are optional. | Edit the profile or request deletion. |
| Course code used to filter groups | Yes, via HTTPS in production | FastAPI on Render returns matching sample groups. The endpoint does not store the selection in a database. | Yes | Clear local app or site data to remove the remembered filter. |
| Sessions, group activity, RSVPs, and typed meeting places | No | SharedPreferences stores activity locally, separately for guests and each signed-in account. | Yes | Clear app or browser site data. |
| Android location coordinates | No | Coordinates are saved with the session on the device. | Yes | Tap **Remove location** before publishing or clear app data to remove saved local records. |
| AI Planner topic, goal, and study time | Yes, via HTTPS in production | FastAPI forwards the inputs to Google Gemini after consent. | Yes | Cancel the consent prompt before sending. Contact the team with questions about requests already sent. |

## App permissions

| Permission | Purpose |
|---|---|
| Internet | Connect to Firebase and FastAPI. |
| Approximate or precise location on Android | Attach the phone's location when requested during session creation. |

In-app account deletion is pending. Clearing app data removes the records
on that device. To request deletion of a Firebase account or profile,
contact the team at the address above.