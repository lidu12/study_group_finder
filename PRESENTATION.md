# Study Group Finder

**Addis Ababa University**  
Lidiya Aramde · Tesnim Hussien · Ruth Zelalem · Tsion Bizuayehu

## 1. The problem and our users

Students often rely on friends and group chats to find classmates who take
the same courses and are available to study. Study Group Finder gives AAU
students one place to find groups by course, organize study sessions, and
generate a study plan.

## 2. What students can do

- Create an account and save their courses and weekly availability.
- Find study groups by course.
- Create a study session with a topic, date, time, and meeting place.
- Attach their phone's location or type a meeting place.
- Join or leave a session and see upcoming sessions on Home.
- Generate an AI study agenda after reviewing the consent prompt.

## 3. Live demonstration

1. Start with the app open and a demo account already signed in. Open
   Profile and show the selected courses and weekly availability.
2. Open Find Groups, select `SEng3112`, and open a matching group.
3. Create a session for tomorrow with `Campus Library` as the meeting
   place. Show it under Upcoming Sessions and demonstrate Join or Leave.
4. Show an error case by trying to publish a session with a past start
   time. Read the message the app displays.
5. Open AI Planner, enter `Flutter navigation` for a one-hour plan, and
   show the consent prompt. Accept it and show the generated agenda.

## 4. Architecture and data flow

Show the [architecture diagram in the README](README.md#architecture).

- Flutter screens display state and forward user actions to Riverpod
  providers and controllers.
- Firebase Authentication handles accounts. Cloud Firestore stores
  student profiles, courses, and availability.
- FastAPI provides group discovery and calls Gemini for the AI Planner.
- SharedPreferences saves study activity on the device so it survives an
  app restart.

For the code example, show how the app rejects a past session start time.
For a future improvement, explain how syncing sessions across devices
would let students see changes made on another phone.

## 5. Testing and teamwork

- The Flutter analyzer reported no issues. All 124 Flutter tests passed
  with 83.6% line coverage.
- Both Chrome integration test files passed, including the session
  persistence test.
- All 4 FastAPI tests and all 3 Firestore rules tests passed.
- On a signed Android build, we checked group discovery, session
  persistence, device location, and AI agenda generation.
- Show one merged pull request and its GitHub Actions checks. Explain
  what the author changed and what the reviewer checked.

See [MILESTONE.md](MILESTONE.md) for test results and [ACCESSIBILITY.md](ACCESSIBILITY.md)
for the accessibility checks.

## 6. What we learned

- A session disappeared after restarting an early build. We connected
  the app to local storage and verified that the session stayed after
  restarting on a phone.
- GPS can take time or be denied. A typed meeting place lets a student
  continue creating a session.
- We used AI tools to help draft and troubleshoot parts of the project.
  We checked the results with automated tests and phone checks. See
  [AI_USAGE.md](AI_USAGE.md) for examples and corrections.

## Rehearsal notes

| Speaker | Part | Time |
| --- | --- | ---: |
| Lidiya | Problem and users | 1 min |
| Tesnim | Account, profile, courses, and availability | 1 min |
| Ruth | Find Groups demo | 2 min |
| Tsion | Session creation, RSVP, and invalid start-time demo | 3 min |
| Lidiya | AI Planner, architecture, and code example | 2 min |
| Ruth | Tests, GitHub Actions, and PR review | 2 min |
| Tesnim | Reflection and AI use | 1 min |
| **Total** | | **12 min** |

Allow 5 minutes for questions. Keep the signed app open on the phone
before starting and have screenshots ready as a backup. Every member
should be ready to explain code outside their own feature.