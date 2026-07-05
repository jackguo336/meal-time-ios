#!/usr/bin/env bash
# Run MealTime UI tests on the iOS Simulator.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
DESTINATION="${DESTINATION:-$("${ROOT}/.cursor/skills/ios-build-test/scripts/simulator-destination.sh")}"
CONFIGURATION="${CONFIGURATION:-Debug}"
ONLY_TESTING="${ONLY_TESTING:-MealTimeUITests}"

cd "${ROOT}"

xcodebuild test \
  -project MealTime.xcodeproj \
  -scheme MealTime \
  -destination "${DESTINATION}" \
  -configuration "${CONFIGURATION}" \
  -only-testing:"${ONLY_TESTING}" \
  CODE_SIGNING_ALLOWED=NO
