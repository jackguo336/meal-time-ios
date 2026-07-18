import Foundation

@Observable
final class AppSettings {
    static let shared = AppSettings()

    private enum Keys {
        static let calendarId = "selectedCalendarId"
        static let calendarName = "selectedCalendarName"
        static let onboardingComplete = "onboardingComplete"
        static let userEmail = "userEmail"
        static let appLanguage = "appLanguage"
        static let timeFormat = "timeFormat"
    }

    var selectedCalendarId: String? {
        didSet { persistOptional(selectedCalendarId, forKey: Keys.calendarId) }
    }

    var selectedCalendarName: String? {
        didSet { persistOptional(selectedCalendarName, forKey: Keys.calendarName) }
    }

    var isOnboardingComplete: Bool {
        didSet { UserDefaults.standard.set(isOnboardingComplete, forKey: Keys.onboardingComplete) }
    }

    var userEmail: String? {
        didSet { persistOptional(userEmail, forKey: Keys.userEmail) }
    }

    var appLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(appLanguage.rawValue, forKey: Keys.appLanguage)
            appLanguage.applyPreferredLanguages()
        }
    }

    var timeFormat: TimeFormat {
        didSet { UserDefaults.standard.set(timeFormat.rawValue, forKey: Keys.timeFormat) }
    }

    /// Locale for the current language and clock preference.
    var resolvedLocale: Locale {
        timeFormat.applying(to: appLanguage.resolvedLocale)
    }

    var hasSelectedCalendar: Bool {
        selectedCalendarId != nil
    }

    private init() {
        let defaults = UserDefaults.standard
        selectedCalendarId = defaults.string(forKey: Keys.calendarId)
        selectedCalendarName = defaults.string(forKey: Keys.calendarName)
        isOnboardingComplete = defaults.bool(forKey: Keys.onboardingComplete)
        userEmail = defaults.string(forKey: Keys.userEmail)
        if let raw = defaults.string(forKey: Keys.appLanguage),
           let language = AppLanguage(rawValue: raw) {
            appLanguage = language
        } else {
            appLanguage = .system
        }
        if let raw = defaults.string(forKey: Keys.timeFormat),
           let format = TimeFormat(rawValue: raw) {
            timeFormat = format
        } else {
            timeFormat = .system
        }
        appLanguage.applyPreferredLanguages()
    }

    func clearSession() {
        selectedCalendarId = nil
        selectedCalendarName = nil
        isOnboardingComplete = false
        userEmail = nil
        // Keep appLanguage and timeFormat across sign-out
    }

    private func persistOptional(_ value: String?, forKey key: String) {
        if let value {
            UserDefaults.standard.set(value, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
}
