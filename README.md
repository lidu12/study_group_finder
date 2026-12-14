# Study Group Finder

A mobile application that helps university students find compatible study partners, organize collaborative study sessions, and improve their learning through an AI-powered study planner.

## Firebase student profiles

Student profiles are stored in Cloud Firestore in the shared Firebase project study-group-finder-team.

The app uses the signed-in Firebase Authentication UID as the profile document ID in the profiles collection. Firestore security rules restrict each student to their own profile.

### Requirements

- Firebase Email/Password Authentication enabled.
- The default Cloud Firestore database created in the shared Firebase project.
- The approved Firestore security rules deployed by the team.

### Run the application

    flutter pub get
    flutter run -d chrome

### Verify profile persistence

1. Register or sign in using a demo student account.
2. Open the Profile screen.
3. If prompted, complete the student profile.
4. Enroll in a course and add an availability slot.
5. Stop the app completely and run it again.
6. Sign in with the same account and verify that the profile, enrolled course, and availability slot are still present.

Each student must only be able to read and update their own profile.
