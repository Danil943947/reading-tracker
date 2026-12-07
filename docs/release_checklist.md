# v1.0.0 release gate — evidence tracker

Do not tick an item merely because files are present. Tick only after observing the result on the Mac / Android device.

- [ ] 01. `flutter pub get` succeeds
- [ ] 02. `dart format --output=none --set-exit-if-changed lib test` succeeds
- [ ] 03. `flutter analyze` reports **No issues found!**
- [ ] 04. `flutter test` passes offline and completes under 15 seconds
- [ ] 05. `bash tool/check_layers.sh` prints no forbidden imports
- [ ] 06. Fake mode launches without network and CRUD persists after restart
- [ ] 07. Real Open Library search and details work
- [ ] 08. Real hosted MockAPI GET / POST / PUT / DELETE work and failures show correctly
- [ ] 09. Offline catalogue shows stale banner after a good cached query
- [ ] 10. Own `applicationId`, app name, launcher icon, Android 12 splash shown
- [ ] 11. Key is generated locally, not committed, release APK signed with this key
- [ ] 12. Arm64 release APK built with `--obfuscate` and versioned symbols saved
- [ ] 13. APK installed on **physical Android** using mobile data, About screenshot in `docs/`
- [ ] 14. GitHub Release published with real APK, changelog, README/screenshots/video (as appropriate for milestone/final)

The final v1.1.0+ checklist must be completed separately. Physical phone test is mandatory unless the instructor expressly approves the emulator.
