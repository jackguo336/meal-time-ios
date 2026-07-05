import Foundation

@Observable
final class AppSettings {
    static let shared = AppSettings()

    private enum Keys {
        static let calendarId = "selectedCalendarId"
        static let calendarName = "selectedCalendarName"
        static let onboardingComplete = "onboardingComplete"
        static let userEmail = "userEmail"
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

    var hasSelectedCalendar: Bool {
        selectedCalendarId != nil
    }

    private init() {
        let defaults = UserDefaults.standard
        selectedCalendarId = defaults.string(forKey: Keys.calendarId)
        selectedCalendarName = defaults.string(forKey: Keys.calendarName)
        isOnboardingComplete = defaults.bool(forKey: Keys.onboardingComplete)
        userEmail = defaults.string(forKey: Keys.userEmail)
    }

    func clearSession() {
        selectedCalendarId = nil
        selectedCalendarName = nil
        isOnboardingComplete = false
        userEmail = nil
    }

    private func persistOptional(_ value: String?, forKey key: String) {
        if let value {
            UserDefaults.standard.set(value, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
}
