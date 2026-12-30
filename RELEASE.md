# Release checklist - Study Group Finder

## Android builds

| Flavour | Application ID | Backend |
| --- | --- | --- |
| Development | `com.aau.studygroupfinder.study_group_finder.dev` | Firebase emulators and local FastAPI |
| Production | `com.aau.studygroupfinder.study_group_finder` | Team Firebase project and hosted HTTPS FastAPI |

The current version is `1.0.0+1`. GitHub Actions builds both flavours and
uploads `production-unsigned-apk` when `PRODUCTION_API_BASE_URL` is set to
the hosted HTTPS endpoint.

## Verification

- [x] An earlier signed production APK opened on a physical Android phone.
- [x] The phone checks covered sign-in, group discovery, location attachment,
  manual meeting-place entry, agenda generation, and session persistence.
- [x] The release checkout passed Flutter analysis, 74 unit and widget tests,
  and both Chrome integration files. See [MILESTONE.md](MILESTONE.md).
- [x] Automated layout, control labels, and contrast were checked at 360 px
  and 900 px. See [ACCESSIBILITY.md](ACCESSIBILITY.md).
- [ ] Rerun verification from a clean checkout of the final submission.
- [ ] Verify the updated signed production build on a physical Android phone.
- [ ] Record final TalkBack and 200% text checks on Android.

## Publish the final release

1. Merge the reviewed release branch into `main` and verify that commit.
2. Push the `final` tag and check that the workflow passes on the tag.
3. Download `production-unsigned-apk` from the run for that commit.
4. Use Android SDK Build Tools to run `zipalign`, sign with `apksigner sign`,
   and check the signed file with `apksigner verify --verbose`.
5. Install the signed APK on an Android phone and test the main flows.
6. Attach the signed APK to the GitHub Release for `final` and check that the
   release link opens.

Keep the signing key, signing password, and server `.env` private.
See [PRIVACY.md](PRIVACY.md) for the app's data-safety table.
