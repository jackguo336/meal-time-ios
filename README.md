# MealTime

iPhone app for scheduling household meals with Google Calendar.

## Setup

1. Follow [Docs/GCP_SETUP.md](Docs/GCP_SETUP.md) to configure Google OAuth and Calendar API.
2. Copy `MealTime/GoogleService-Info.plist.example` to `MealTime/GoogleService-Info.plist` and fill in your client ID values (or download from Google Cloud Console).
3. Open `MealTime.xcodeproj` in Xcode and run on a device or simulator.

## Features

- **Dashboard** — next meal, attendee RSVP (via Google Calendar), late markers
- **Schedule** — weekly grid, edit times (one-off or recurring with automatic series merge/split)
- **Settings** — switch calendar, sign out, default meal setup

## Requirements

- iOS 17+
- Xcode 15+
