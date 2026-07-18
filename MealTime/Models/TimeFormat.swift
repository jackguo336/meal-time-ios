import Foundation

/// Per-app clock preference for displaying and editing meal times.
enum TimeFormat: String, CaseIterable, Identifiable {
    case system
    case twelveHour = "12"
    case twentyFourHour = "24"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system:
            String.appLocalized("System")
        case .twelveHour:
            String.appLocalized("12-hour")
        case .twentyFourHour:
            String.appLocalized("24-hour")
        }
    }

    /// Applies the selected hour cycle onto a language locale (System copies the device cycle).
    func applying(to locale: Locale) -> Locale {
        withHourCycle(resolvedHourCycle, from: locale)
    }

    func uses12HourClock(locale: Locale) -> Bool {
        switch self {
        case .twelveHour:
            return true
        case .twentyFourHour:
            return false
        case .system:
            let format = DateFormatter.dateFormat(
                fromTemplate: "j",
                options: 0,
                locale: .autoupdatingCurrent
            ) ?? ""
            return format.contains("a")
        }
    }

    /// Shared style for meal times on the schedule and elsewhere.
    func dateTimeFormatStyle(locale: Locale) -> Date.FormatStyle {
        if uses12HourClock(locale: locale) {
            .dateTime.hour(.defaultDigits(amPM: .abbreviated)).minute().locale(locale)
        } else {
            .dateTime.hour(.twoDigits(amPM: .omitted)).minute().locale(locale)
        }
    }

    private var resolvedHourCycle: Locale.HourCycle {
        switch self {
        case .system:
            Locale.autoupdatingCurrent.hourCycle
        case .twelveHour:
            .oneToTwelve
        case .twentyFourHour:
            .zeroToTwentyThree
        }
    }

    private func withHourCycle(_ hourCycle: Locale.HourCycle, from locale: Locale) -> Locale {
        var components = Locale.Components(locale: locale)
        components.hourCycle = hourCycle
        return Locale(components: components)
    }
}
