import Foundation

extension Locale {
    /// Locale for the user's in-app language preference (falls back to device).
    static var app: Locale {
        AppSettings.shared.appLanguage.resolvedLocale
    }
}

extension Bundle {
    /// `.lproj` bundle for the in-app language. `String(localized:locale:)` alone does not
    /// reliably follow runtime `AppleLanguages` / locale changes with String Catalogs.
    static var forAppLanguage: Bundle {
        if let name = AppSettings.shared.appLanguage.lprojName,
           let bundle = localizationBundle(named: name) {
            return bundle
        }

        let available = Bundle.main.localizations.filter { $0 != "Base" }
        let preferences = Locale.preferredLanguages
        if let match = Bundle.preferredLocalizations(from: available, forPreferences: preferences).first,
           let bundle = localizationBundle(named: match) {
            return bundle
        }
        return .main
    }

    private static func localizationBundle(named name: String) -> Bundle? {
        guard let path = Bundle.main.path(forResource: name, ofType: "lproj") else { return nil }
        return Bundle(path: path)
    }
}

extension String {
    /// Looks up a catalog string using the in-app language, not only the process locale.
    static func appLocalized(_ key: String.LocalizationValue) -> String {
        String(localized: key, bundle: .forAppLanguage, locale: .app)
    }
}
