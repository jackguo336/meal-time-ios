# Google Cloud setup for MealTime

## 1. Create a Google Cloud project

1. Open [Google Cloud Console](https://console.cloud.google.com/).
2. Create a project (e.g. `MealTime`).

## 2. Enable Google Calendar API

1. **APIs & Services** → **Library**.
2. Search for **Google Calendar API** → **Enable**.

## 3. OAuth consent screen

1. **APIs & Services** → **OAuth consent screen**.
2. Choose **External** (or **Internal** for Workspace).
3. Add app name and support email.
4. Add scope: `https://www.googleapis.com/auth/calendar`.
5. Add test users while in **Testing** mode.

## 4. iOS OAuth client

1. **APIs & Services** → **Credentials** → **Create credentials** → **OAuth client ID**.
2. Application type: **iOS**.
3. Bundle ID: `com.jackg.MealTime` (must match Xcode).
4. Download **GoogleService-Info.plist** and add it to the `MealTime` target in Xcode (copy from `MealTime/GoogleService-Info.plist.example` and fill in values).

## 5. URL scheme (OAuth redirect)

From `GoogleService-Info.plist`, copy `REVERSED_CLIENT_ID` (e.g. `com.googleusercontent.apps.123456-abcdef`).

In Xcode → MealTime target → **Info** → **URL Types** → add:

- **Identifier:** `GoogleSignIn`
- **URL Schemes:** your `REVERSED_CLIENT_ID`

Or set build setting `INFOPLIST_KEY_CFBundleURLTypes` if using generated Info.plist.

## 6. Run the app

1. Build and run on a **physical device** or simulator signed into a Google account.
2. Sign in when prompted; grant Calendar access.
3. Create or join a MealTime calendar during onboarding.

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Sign-in fails | Verify bundle ID, plist, and URL scheme |
| 403 on Calendar API | Enable Calendar API; add scope to consent screen |
| No calendars listed | Account must have writer/owner on at least one calendar |
