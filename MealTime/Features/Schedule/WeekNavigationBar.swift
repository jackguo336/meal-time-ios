import SwiftUI

struct WeekNavigationBar: View {
    @Binding var weekStart: Date
    @Binding var showDatePicker: Bool

    @Environment(\.locale) private var locale

    private var weekEnd: Date {
        Calendar.current.date(byAdding: .day, value: 6, to: weekStart) ?? weekStart
    }

    private var weekLabel: String {
        let start = weekStart.formatted(
            .dateTime.month(.abbreviated).day().locale(locale)
        )
        let end = weekEnd.formatted(
            .dateTime.month(.abbreviated).day().year().locale(locale)
        )
        return "\(start) – \(end)"
    }

    private var isCurrentWeek: Bool {
        weekStart == WeekRange.startOfWeek(containing: Date())
    }

    var body: some View {
        HStack(spacing: 12) {
            weekNavButton(systemName: "chevron.left") {
                shiftWeek(by: -7)
            }

            Button {
                showDatePicker = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "calendar")
                        .font(.subheadline)
                        .foregroundStyle(MealTimeTheme.primary)

                    Text(weekLabel)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)

                    if isCurrentWeek {
                        Text("This week")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(MealTimeTheme.primary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(MealTimeTheme.primary.opacity(0.1))
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(MealTimeTheme.border, lineWidth: 1)
                }
            }
            .buttonStyle(OutlinedButtonStyle())

            weekNavButton(systemName: "chevron.right") {
                shiftWeek(by: 7)
            }
        }
        .padding(.horizontal)
    }

    private func weekNavButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(MealTimeTheme.mutedForeground)
                .frame(width: 16, height: 16)
                .padding(8)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(MealTimeTheme.border, lineWidth: 1)
                }
        }
        .buttonStyle(OutlinedButtonStyle())
    }

    private func shiftWeek(by days: Int) {
        if let newStart = Calendar.current.date(byAdding: .day, value: days, to: weekStart) {
            weekStart = WeekRange.startOfWeek(containing: newStart)
        }
    }
}

private struct OutlinedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                configuration.isPressed ? MealTimeTheme.headerBackground : MealTimeTheme.background,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
    }
}

#Preview {
    @Previewable @State var weekStart = WeekRange.startOfWeek(containing: Date())
    @Previewable @State var showDatePicker = false
    WeekNavigationBar(weekStart: $weekStart, showDatePicker: $showDatePicker)
}
