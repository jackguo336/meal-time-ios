import SwiftUI

struct NextMealHeaderView: View {
    let event: MealEvent

    @Environment(AppModel.self) private var appModel
    @Environment(\.locale) private var locale
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private let primaryColor = Color.orange

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            VStack(spacing: 0) {
                mealBadge(relativeTo: context.date)
                    .padding(.bottom, 24)

                timeDisplay

                countdownView(relativeTo: context.date)
                    .padding(.top, 8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32)
        }
        .accessibilityElement(children: .combine)
    }

    private func mealBadge(relativeTo now: Date) -> some View {
        HStack(spacing: 8) {
            Image(systemName: event.mealType.iconName)
                .font(.body.weight(.semibold))
            Text(badgeText(relativeTo: now))
                .font(.subheadline.weight(.bold))
                .tracking(3)
        }
        .foregroundStyle(primaryColor)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(primaryColor.opacity(0.1))
        .clipShape(Capsule())
    }

    private var timeDisplay: some View {
        let parts = timeComponents(from: event.startTime)

        return HStack(alignment: .bottom, spacing: 2) {
            Text(parts.hour)
                .font(.system(size: hourSize, weight: .bold, design: .serif))
                .monospacedDigit()
                .foregroundStyle(.primary)

            PulsingColon()
                .font(.system(size: colonSize, weight: .bold, design: .serif))
                .padding(.bottom, hourSize * 0.06)

            Text(parts.minute)
                .font(.system(size: hourSize, weight: .bold, design: .serif))
                .monospacedDigit()
                .foregroundStyle(.primary)

            if !parts.period.isEmpty {
                Text(parts.period)
                    .font(.system(size: periodSize, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(.leading, 6)
                    .padding(.bottom, hourSize * 0.17)
            }
        }
    }

    private func countdownView(relativeTo now: Date) -> some View {
        let countdown = countdownText(from: now)
        let isNow = countdown == String.appLocalized("Now")

        return HStack(spacing: 8) {
            Image(systemName: "timer")
                .font(.subheadline)
            Text(
                isNow
                    ? String.appLocalized("Happening now")
                    : String.appLocalized("in \(countdown)")
            )
            .font(.body.weight(.medium))
            .tracking(0.5)
        }
        .foregroundStyle(.secondary)
    }

    private var hourSize: CGFloat {
        horizontalSizeClass == .compact ? 96 : 120
    }

    private var colonSize: CGFloat {
        horizontalSizeClass == .compact ? 80 : 96
    }

    private var periodSize: CGFloat {
        horizontalSizeClass == .compact ? 28 : 36
    }

    private func badgeText(relativeTo now: Date) -> String {
        let calendar = Calendar.current
        let mealName = event.mealType.displayName
        let text: String
        if calendar.isDateInToday(event.startTime) {
            text = String.appLocalized("Next \(mealName)")
        } else if calendar.isDateInTomorrow(event.startTime) {
            text = String.appLocalized("Tomorrow's \(mealName)")
        } else {
            text = String.appLocalized("Upcoming \(mealName)")
        }
        return text.uppercased(with: locale)
    }

    private func timeComponents(from date: Date) -> (hour: String, minute: String, period: String) {
        let calendar = Calendar.current
        let minute = calendar.component(.minute, from: date)
        let uses12Hour = appModel.settings.timeFormat.uses12HourClock(locale: locale)

        if uses12Hour {
            let hour24 = calendar.component(.hour, from: date)
            let hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12
            let periodFormatter = DateFormatter()
            periodFormatter.locale = locale
            periodFormatter.setLocalizedDateFormatFromTemplate("a")
            return (
                hour: String(hour12),
                minute: String(format: "%02d", minute),
                period: periodFormatter.string(from: date)
            )
        }

        let hour = calendar.component(.hour, from: date)
        return (
            hour: String(format: "%02d", hour),
            minute: String(format: "%02d", minute),
            period: ""
        )
    }

    private func countdownText(from now: Date) -> String {
        let interval = event.startTime.timeIntervalSince(now)
        if interval <= 0 { return String.appLocalized("Now") }

        let duration = Duration.seconds(interval)
        return duration.formatted(
            .units(allowed: [.hours, .minutes], width: .abbreviated, maximumUnitCount: 2)
            .locale(locale)
        )
    }
}

private struct PulsingColon: View {
    private let primaryColor = Color.orange

    var body: some View {
        TimelineView(.animation(minimumInterval: 1, paused: false)) { context in
            let phase = context.date.timeIntervalSinceReferenceDate
            let opacity = 0.45 + 0.55 * (sin(phase * .pi) * 0.5 + 0.5)

            Text(":")
                .foregroundStyle(primaryColor)
                .opacity(opacity)
        }
    }
}

#Preview("Tomorrow's lunch") {
    let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
    var components = Calendar.current.dateComponents([.year, .month, .day], from: tomorrow)
    components.hour = 12
    components.minute = 0
    let start = Calendar.current.date(from: components) ?? tomorrow

    return NextMealHeaderView(
        event: PreviewFixtures.meal(mealType: .lunch, startTime: start)
    )
    .padding()
    .environment(AppModel.previewMainApp())
}

#Preview("Today") {
    NextMealHeaderView(event: PreviewFixtures.upcomingDinner)
        .padding()
        .environment(AppModel.previewMainApp())
}
