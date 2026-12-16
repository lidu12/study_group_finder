# Release checklist — Study Group Finder

## App identity

- [x] Android application ID: `com.aau.studygroupfinder.study_group_finder`.
- [x] Current version and build: `1.0.0+1`.
- [ ] Review the launcher icon and splash screen for the final build.

## Configuration

- [x] The development setup uses FastAPI on `127.0.0.1:8000` and the
  team's Firebase project for authentication and profiles.
- [x] Firestore profile rules restrict access to the signed-in owner.
- [ ] Configure development and production flavours and verify the
  production endpoints.
- [ ] Review release logging, permissions, and secret handling.

## Quality

- [x] Verified the saved course filter, FastAPI groups, and Firebase profile
  flows in Chrome.
- [x] On the Find Groups branch, the analyzer found no issues and all
  29 Flutter tests passed using Flutter 3.47.7.
- [ ] Rerun the required checks on the exact Milestone 2 submission commit.
- [ ] Complete the Android accessibility audit, including TalkBack and
  200% text. Check supported themes and languages.
- [ ] Check offline behaviour and denied permissions for the final build.

## Build and distribution

- [ ] Configure Android release signing and back up the keystore securely.
- [ ] Build a signed production APK and check its size.
- [ ] If obfuscation is enabled, keep the matching debug symbols.
- [ ] Document how testers will receive and install the signed build.
- [ ] Check that the privacy policy matches the final app.
- [ ] Record tester feedback and review any crash reports.
- [ ] Push the `m2` tag after final verification.