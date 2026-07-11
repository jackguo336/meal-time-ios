import Foundation

/// Per-app language preference. Add cases as new locales are added to Localizable.xcstrings.
enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english = "en"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system:
            String(localized: "System", comment: "Language setting: follow device language")
        case .english:
            String(localized: "English", comment: "Language name")
        }
    }

    /// Locale to inject into the SwiftUI environment. `nil` means use the device locale.
    var localeOverride: Locale? {
        switch self {
        case .system: nil
        case .english: Locale(identifier: "en")
        }
    }

    var resolvedLocale: Locale {
        localeOverride ?? .autoupdatingCurrent
    }

    /// Updates `AppleLanguages` so `String(localized:)` and Bundle lookups match the preference.
    func applyPreferredLanguages() {
        let defaults = UserDefaults.standard
        switch self {
        case .system:
            defaults.removeObject(forKey: "AppleLanguages")
        case .english:
            defaults.set(["en"], forKey: "AppleLanguages")
        }
    }
}
