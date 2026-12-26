# Study Group Finder

Study Group Finder helps Addis Ababa University students discover study
groups, organize study sessions, and manage their courses and availability.

## Milestone 2 features

- Find Groups loads sample groups from a local FastAPI service and remembers
  the selected course after the app restarts.
- Students can register and sign in with Firebase Authentication. Cloud
  Firestore stores their profile, selected courses, and availability.
- Guests can explore the app. The Profile screen prompts them to sign in.

## Requirements

- Flutter **3.47.7**
- Python **3.13**
- Google Chrome
- Internet access for package downloads and Firebase

Run the commands from the repository root, the folder containing `lib`,
`backend`, and `pubspec.yaml`.

## 1. Start FastAPI

In a PowerShell terminal, run:

```powershell
python -m venv backend\.venv
.\backend\.venv\Scripts\python.exe -m pip install -r backend\requirements.txt
.\backend\.venv\Scripts\python.exe -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
```

Leave this terminal running. Open [the groups endpoint](http://127.0.0.1:8000/groups)
to confirm that four sample groups are returned. See the [backend README](backend/README.md)
for macOS and Linux commands and more API examples.

## 2. Start the Flutter app

Open a second terminal in the repository root:

```powershell
flutter --version
flutter pub get
flutter run -d web-server --web-hostname localhost --web-port 5173
```

Open [the app in Chrome](http://localhost:5173). Use this same address
when checking whether a selection survives a restart. The backend allows
the web app on port `5173`.

## 3. Verify the app flows

### Find Groups and the saved filter

1. Open **Find Groups**. Choose **All** to see the four sample groups.
2. Choose **SEng3112**. Only **Flutter & Dart Pioneers** should appear.
3. With a course selected, stop Flutter by pressing `q` in its terminal.
   Restart Flutter, reopen the same address, and check that the same course
   is still selected.
4. To check error handling, stop FastAPI, then select a different course.
   Restart FastAPI and click **Retry**. The results should load again.

### Firebase sign-in and profile storage

The committed Firebase configuration points to the team's
`study-group-finder-team` project.

1. Open **Profile → Sign In**. Register a demo account if needed, using
   sample profile details. Keep the password private.
2. Sign in, open **Profile**, select a course, and add an availability slot.
3. Stop and restart Flutter. If prompted, sign in with the same account.
   Confirm that the saved course and availability still appear.
4. Sign out and choose **Explore as Guest Student**. Home should say
   **Welcome, Guest!**. Profile should show a sign-in prompt.

## 4. Run verification

In the repository root, run:

```powershell
flutter pub get
flutter analyze --fatal-infos
flutter test --coverage
```

To run the FastAPI tests after setting up the backend environment:

```powershell
.\backend\.venv\Scripts\python.exe -m unittest discover -s backend\tests -v
```

See [MILESTONE.md](MILESTONE.md) for the verification results and each
team member's contributions.

## Development Firebase

The development app can use local Firebase emulators. From the repository
root, start the Auth and Firestore emulators with:

```powershell
firebase emulators:start --only auth,firestore --project demo-study-group-finder
```

In another terminal, run the Flutter web app in Chrome against those emulators:

```powershell
flutter run -d chrome --web-port 5173 --dart-define=USE_FIREBASE_EMULATORS=true
```

The Auth emulator uses port `9099`, Firestore uses `8081`, and the Emulator UI
uses `4000` at [http://127.0.0.1:4000](http://127.0.0.1:4000).

To run the Firestore profile security-rules tests, with Java and Firebase CLI
available, run this from the repository root:

```powershell
firebase emulators:exec --only firestore --project demo-study-group-finder "node --test rules-tests/profiles.test.mjs"
```

The tests load the repository's current `firestore.rules` file.
