import Foundation

/// Per-app language preference. Add cases as new locales are added to Localizable.xcstrings.
enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english = "en"
    case simplifiedChinese = "zh-Hans"

    var id: String { rawValue }

    /// Shown in the language picker. Language options use their own language; System stays app-localized.
    var displayName: String {
        switch self {
        case .system:
            String.appLocalized("System")
        case .english:
            "English"
        case .simplifiedChinese:
            "简体中文"
        }
    }

    /// Locale to inject into the SwiftUI environment. `nil` means use the device locale.
    var localeOverride: Locale? {
        switch self {
        case .system: nil
        case .english: Locale(identifier: "en")
        case .simplifiedChinese: Locale(identifier: "zh-Hans")
        }
    }

    /// Matching `.lproj` folder name in the app bundle. `nil` means follow the device language.
    var lprojName: String? {
        switch self {
        case .system: nil
        case .english: "en"
        case .simplifiedChinese: "zh-Hans"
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
        case .simplifiedChinese:
            defaults.set(["zh-Hans"], forKey: "AppleLanguages")
        }
    }
}
