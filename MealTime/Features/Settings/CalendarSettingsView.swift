import SwiftUI

struct CalendarSettingsView: View {
    @Environment(AppModel.self) private var appModel
    @State private var calendars: [CalendarListEntry] = []
    @State private var isLoading = false

    var body: some View {
        List {
            if isLoading {
                ProgressView()
            }
            ForEach(calendars) { calendar in
                Button {
                    appModel.selectCalendar(calendar)
                } label: {
                    HStack {
                        Text(calendar.summary ?? calendar.id)
                        Spacer()
                        if appModel.settings.selectedCalendarId == calendar.id {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.tint)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .mealTimeScrollStyle()
        .navigationTitle("MealTime calendar")
        .task { await loadCalendars() }
    }

    private func loadCalendars() async {
        isLoading = true
        await appModel.loadCalendars()
        calendars = appModel.writableCalendars
        isLoading = false
    }
}

#Preview {
    NavigationStack {
        CalendarSettingsView()
    }
    .environment(AppModel.previewMainApp())
}
