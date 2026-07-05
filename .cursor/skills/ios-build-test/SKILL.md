---
name: ios-build-test
description: >-
  Build and test the MealTime iOS app with xcodebuild. Use when building the
  app, running unit or UI tests, verifying Swift changes compile, debugging
  test failures, or when the user mentions Xcode, iOS simulator, xcodebuild,
  MealTimeTests, or MealTimeUITests.
---

# MealTime iOS Build & Test

## Project facts

| Item | Value |
|------|-------|
| Project | `MealTime.xcodeproj` |
| Scheme | `MealTime` |
| App target | `MealTime` (iOS 17+) |
| Unit tests | `MealTimeTests` — Swift Testing (`import Testing`) |
| UI tests | `MealTimeUITests` — XCTest |
| Test deployment target | iOS **26.5** (simulator OS must be ≥ 26.5 for tests) |
| SPM | GoogleSignIn-iOS and transitive Google packages |

## Agent requirements

1. **Run from repo root**: `/Users/jackg/Dev/MealTime`
2. **Request `all` permissions** for shell commands — sandbox blocks CoreSimulator, DerivedData, and SwiftPM caches.
3. **Prefer the helper scripts** in [scripts/](scripts/) — they pick a valid simulator destination automatically.
4. After code changes, **build then run unit tests** before reporting success.

## Quick commands

```bash
# Build (simulator)
.cursor/skills/ios-build-test/scripts/build.sh

# Unit tests (all MealTimeTests)
.cursor/skills/ios-build-test/scripts/test-unit.sh

# Single test type
ONLY_TESTING=MealTimeTests/RRULEParserTests .cursor/skills/ios-build-test/scripts/test-unit.sh

# UI tests (slower; includes launch performance test)
.cursor/skills/ios-build-test/scripts/test-ui.sh

# Save xcresult bundle
RESULT_BUNDLE=/tmp/MealTimeTests.xcresult .cursor/skills/ios-build-test/scripts/test-unit.sh
```

Make scripts executable once if needed: `chmod +x .cursor/skills/ios-build-test/scripts/*.sh`

## Simulator destination

Test targets require **iOS 26.5**. The app target only needs iOS 17+.

`scripts/simulator-destination.sh` prints a `-destination` value:
- Uses a **booted iPhone** simulator when available
- Otherwise uses `iPhone 17 Pro` on iOS 26.5

Override when needed:

```bash
DESTINATION='platform=iOS Simulator,name=iPhone 17,OS=26.5' scripts/build.sh
MIN_OS=26.5 PREFERRED_NAME='iPhone 17' scripts/simulator-destination.sh
```

List simulators: `xcrun simctl list devices available`

## Raw xcodebuild (when scripts are not suitable)

```bash
cd /Users/jackg/Dev/MealTime

DEST="$(.cursor/skills/ios-build-test/scripts/simulator-destination.sh)"

# Build
xcodebuild build \
  -project MealTime.xcodeproj \
  -scheme MealTime \
  -destination "$DEST" \
  -configuration Debug \
  CODE_SIGNING_ALLOWED=NO

# Unit tests
xcodebuild test \
  -project MealTime.xcodeproj \
  -scheme MealTime \
  -destination "$DEST" \
  -only-testing:MealTimeTests \
  CODE_SIGNING_ALLOWED=NO

# Generic simulator build (no run destination)
xcodebuild build \
  -project MealTime.xcodeproj \
  -scheme MealTime \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO
```

`CODE_SIGNING_ALLOWED=NO` is fine for simulator builds in automation. Device builds need a development team in Xcode.

## Unit test inventory

| Test type | File | Examples |
|-----------|------|----------|
| `RRULEParserTests` | `MealTimeTests/RRULEParserTests.swift` | `parsesBYDAY`, `makeWeeklyRule` |
| `MealEventMapperTests` | `MealTimeTests/MealEventMapperTests.swift` | calendar event mapping |
| `ParticipantListBuilderTests` | `MealTimeTests/ParticipantListBuilderTests.swift` | attendee rows |
| `WeekRangeTests` | `MealTimeTests/WeekRangeTests.swift` | week boundaries |
| `ParticipantDisplayTests` | `MealTimeTests/ParticipantListBuilderTests.swift` | RSVP display status |

Filter with `-only-testing:MealTimeTests/<TestStructName>`.

## Troubleshooting

| Error | Fix |
|-------|-----|
| `doesn't match MealTimeTests's iOS Simulator 26.5 deployment target` | Use a simulator on iOS 26.5+ (`simulator-destination.sh` handles this) |
| `Unable to find a device matching` | Run `xcrun simctl list devices available`; update `PREFERRED_NAME` / `MIN_OS` |
| Package resolve / `.dia` permission errors | Re-run with `all` permissions (not sandboxed) |
| `Supported platforms for the buildables in the current scheme is empty` | Warning only; build/test usually still succeed |
| Google Sign-In at runtime | Requires `MealTime/GoogleService-Info.plist` (see `Docs/GCP_SETUP.md`) — not needed for compile/unit tests |

## Workflow after Swift changes

```
Task Progress:
- [ ] Run build.sh
- [ ] Run test-unit.sh (or targeted ONLY_TESTING)
- [ ] If UI-affecting: run test-ui.sh
- [ ] Report build/test output; fix failures before finishing
```

## Verified (2026-07-04)

- `simulator-destination.sh` → `platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5`
- `build.sh` → **BUILD SUCCEEDED**
- `test-unit.sh` → **TEST SUCCEEDED** (full suite and `ONLY_TESTING=MealTimeTests/RRULEParserTests`)
- `generic/platform=iOS Simulator` build → **BUILD SUCCEEDED**
