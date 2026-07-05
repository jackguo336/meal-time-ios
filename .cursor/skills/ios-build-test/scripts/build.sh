#!/usr/bin/env bash
# Build MealTime for the iOS Simulator.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
DESTINATION="${DESTINATION:-$("${ROOT}/.cursor/skills/ios-build-test/scripts/simulator-destination.sh")}"
CONFIGURATION="${CONFIGURATION:-Debug}"

cd "${ROOT}"

xcodebuild build \
  -project MealTime.xcodeproj \
  -scheme MealTime \
  -destination "${DESTINATION}" \
  -configuration "${CONFIGURATION}" \
  CODE_SIGNING_ALLOWED=NO
