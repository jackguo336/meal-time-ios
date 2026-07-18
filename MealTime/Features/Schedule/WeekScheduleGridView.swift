import SwiftUI

struct WeekScheduleGridView: View {
    let week: [WeekDaySchedule]
    let onSelect: (MealEditContext) -> Void
    let onCreate: (Date, MealType) -> Void

    @Environment(AppModel.self) private var appModel
    @Environment(\.locale) private var locale

    @State private var scrollViewportWidth: CGFloat = 0

    private let dayColumnWidth: CGFloat = 108
    private let mealColumnWidth: CGFloat = 96
    private let columnSpacing: CGFloat = 24
    private let headerHeight: CGFloat = 44
    private let dataRowHeight: CGFloat = 58
    private let horizontalPadding: CGFloat = 16

    private var stickySectionWidth: CGFloat {
        horizontalPadding + dayColumnWidth + horizontalPadding
    }

    private var scrollableContentWidth: CGFloat {
        let mealCount = CGFloat(MealType.allCases.count)
        let columnsWidth = mealColumnWidth * mealCount + columnSpacing * max(mealCount - 1, 0)
        return columnsWidth + horizontalPadding * 2
    }

    private var showsTrailingScrollHint: Bool {
        scrollableContentWidth > scrollViewportWidth + 1
    }

    var body: some View {
        HStack(spacing: 0) {
            stickyDayColumn
            scrollableMealColumns
        }
        .background(MealTimeTheme.card)
        .overlay(alignment: .trailing) {
            if showsTrailingScrollHint {
                trailingScrollFade
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(MealTimeTheme.border, lineWidth: 1)
        }
    }

    private var trailingScrollFade: some View {
        LinearGradient(
            colors: [
                MealTimeTheme.card.opacity(0),
                MealTimeTheme.card.opacity(0.75),
                Color.black.opacity(0.08),
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
        .frame(width: 32)
        .allowsHitTesting(false)
    }

    private var stickyDayColumn: some View {
        VStack(spacing: 0) {
            Text("Day")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .padding(.horizontal, horizontalPadding)
                .frame(width: stickySectionWidth, height: headerHeight, alignment: .leading)
                .background(MealTimeTheme.headerBackground)

            ForEach(week) { day in
                rowDivider
                stickyDayRow(day)
            }
        }
        .frame(width: stickySectionWidth)
        .background(MealTimeTheme.card)
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(MealTimeTheme.border)
                .frame(width: 1)
        }
        .shadow(color: .black.opacity(0.06), radius: 4, x: 2, y: 0)
        .zIndex(1)
    }

    private var scrollableMealColumns: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            VStack(spacing: 0) {
                mealHeaderRow

                ForEach(week) { day in
                    rowDivider
                    scrollableMealRow(day)
                }
            }
            .frame(width: scrollableContentWidth)
        }
        .background {
            GeometryReader { geometry in
                Color.clear.preference(
                    key: ScrollViewportWidthKey.self,
                    value: geometry.size.width
                )
            }
        }
        .onPreferenceChange(ScrollViewportWidthKey.self) { scrollViewportWidth = $0 }
    }

    private var mealHeaderRow: some View {
        HStack(spacing: columnSpacing) {
            ForEach(MealType.allCases) { meal in
                Text(meal.displayName)
                    .frame(width: mealColumnWidth, alignment: .leading)
            }
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(.primary)
        .padding(.horizontal, horizontalPadding)
        .frame(height: headerHeight, alignment: .leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(MealTimeTheme.headerBackground)
    }

    private func stickyDayRow(_ day: WeekDaySchedule) -> some View {
        let isToday = Calendar.current.isDateInToday(day.date)

        return dayColumn(day, isToday: isToday)
            .padding(.horizontal, horizontalPadding)
            .frame(width: stickySectionWidth, height: dataRowHeight, alignment: .leading)
            .background(isToday ? MealTimeTheme.todayBackground : MealTimeTheme.card)
            .overlay(alignment: .leading) {
                if isToday {
                    Rectangle()
                        .fill(MealTimeTheme.primary)
                        .frame(width: 4)
                }
            }
    }

    private func scrollableMealRow(_ day: WeekDaySchedule) -> some View {
        let isToday = Calendar.current.isDateInToday(day.date)

        return HStack(alignment: .center, spacing: columnSpacing) {
            ForEach(MealType.allCases) { meal in
                mealCell(day: day, mealType: meal)
                    .frame(width: mealColumnWidth, alignment: .leading)
            }
        }
        .padding(.horizontal, horizontalPadding)
        .frame(height: dataRowHeight, alignment: .leading)
        .background(isToday ? MealTimeTheme.todayBackground : MealTimeTheme.card)
    }

    private func dayColumn(_ day: WeekDaySchedule, isToday: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(day.date, format: .dateTime.weekday(.wide))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isToday ? MealTimeTheme.primary : .primary)

            Text(day.date, format: .dateTime.month(.abbreviated).day())
                .font(.caption)
                .foregroundStyle(MealTimeTheme.mutedForeground)
        }
    }

    @ViewBuilder
    private func mealCell(day: WeekDaySchedule, mealType: MealType) -> some View {
        if let event = day.event(for: mealType) {
            Button {
                onSelect(MealEditContext(mode: .edit(event)))
            } label: {
                mealTimeLabel(for: event)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        } else {
            Button {
                onCreate(day.date, mealType)
            } label: {
                Text("—")
                    .font(.subheadline)
                    .foregroundStyle(MealTimeTheme.mutedForeground.opacity(0.4))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .contextMenu {
                Button("Add meal") {
                    onCreate(day.date, mealType)
                }
            }
        }
    }

    @ViewBuilder
    private func mealTimeLabel(for event: MealEvent) -> some View {
        let hasOverride = event.isModifiedException
        let weeklyTime = event.originalStartTime
        let timeFormat = appModel.settings.timeFormat.dateTimeFormatStyle(locale: locale)

        VStack(alignment: .leading, spacing: 2) {
            if hasOverride, let weeklyTime {
                Text(weeklyTime, format: timeFormat)
                    .font(.caption)
                    .foregroundStyle(MealTimeTheme.mutedForeground)
                    .strikethrough()
            }

            Text(event.startTime, format: timeFormat)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(hasOverride ? MealTimeTheme.overrideText : .primary)
        }
    }

    private var rowDivider: some View {
        Divider()
            .overlay(MealTimeTheme.border)
    }
}

private struct ScrollViewportWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

#Preview {
    WeekScheduleGridView(
        week: PreviewFixtures.weekSchedule,
        onSelect: { _ in },
        onCreate: { _, _ in }
    )
    .padding()
    .mealTimeContentBackground()
    .environment(AppModel.previewMainApp())
}
