import SwiftUI

struct NextMealHeaderView: View {
    let event: MealEvent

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

            Text(parts.period)
                .font(.system(size: periodSize, weight: .semibold))
                .foregroundStyle(.secondary)
                .padding(.leading, 6)
                .padding(.bottom, hourSize * 0.17)
        }
    }

    private func countdownView(relativeTo now: Date) -> some View {
        let countdown = countdownText(from: now)

        return HStack(spacing: 8) {
            Image(systemName: "timer")
                .font(.subheadline)
            Text(countdown == "Now" ? "Happening now" : "in \(countdown)")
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
        let prefix: String
        let calendar = Calendar.current
        if calendar.isDateInToday(event.startTime) {
            prefix = "Next"
        } else if calendar.isDateInTomorrow(event.startTime) {
            prefix = "Tomorrow's"
        } else {
            prefix = "Upcoming"
        }
        return "\(prefix) \(event.mealType.displayName)".uppercased()
    }

    private func timeComponents(from date: Date) -> (hour: String, minute: String, period: String) {
        let calendar = Calendar.current
        let hour24 = calendar.component(.hour, from: date)
        let minute = calendar.component(.minute, from: date)
        let hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12
        return (
            hour: String(hour12),
            minute: String(format: "%02d", minute),
            period: hour24 >= 12 ? "PM" : "AM"
        )
    }

    private func countdownText(from now: Date) -> String {
        let interval = event.startTime.timeIntervalSince(now)
        if interval <= 0 { return "Now" }

        let totalMinutes = Int(interval / 60)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60

        if hours > 0, minutes > 0 {
            return "\(hours)h \(minutes)m"
        }
        if hours > 0 {
            return "\(hours)h"
        }
        return "\(minutes)m"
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
}

#Preview("Today") {
    NextMealHeaderView(event: PreviewFixtures.upcomingDinner)
        .padding()
}
