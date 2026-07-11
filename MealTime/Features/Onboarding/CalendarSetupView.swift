import SwiftUI

struct CalendarSetupView: View {
    @Environment(AppModel.self) private var appModel
    let onContinue: () -> Void

    @State private var mode: Mode = .join
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var newCalendarName: String

    enum Mode: CaseIterable, Identifiable {
        case join
        case create

        var id: Self { self }

        var label: String {
            switch self {
            case .join:
                String(localized: "Join existing", comment: "Calendar setup mode")
            case .create:
                String(localized: "Create new", comment: "Calendar setup mode")
            }
        }
    }

    init(onContinue: @escaping () -> Void) {
        self.onContinue = onContinue
        _newCalendarName = State(initialValue: String(localized: "MealTime", comment: "Default calendar name"))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Picker("Mode", selection: $mode) {
                ForEach(Mode.allCases) { m in
                    Text(m.label).tag(m)
                }
            }
            .pickerStyle(.segmented)

            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
            } else if let errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.footnote)
            } else {
                switch mode {
                case .join:
                    joinList
                case .create:
                    createForm
                }
            }

            Spacer()

            Button("Continue") {
                onContinue()
            }
            .buttonStyle(.borderedProminent)
            .disabled(!appModel.settings.hasSelectedCalendar)
            .frame(maxWidth: .infinity)
        }
        .padding()
        .task { await load() }
    }

    private var joinList: some View {
        List(appModel.writableCalendars) { calendar in
            Button {
                appModel.selectCalendar(calendar)
            } label: {
                HStack {
                    Text(calendar.summary ?? calendar.id)
                    Spacer()
                    if appModel.settings.selectedCalendarId == calendar.id {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.tint)
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .listStyle(.plain)
        .mealTimeScrollStyle()
    }

    private var createForm: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Calendar name", text: $newCalendarName)
                .textFieldStyle(.roundedBorder)
            Button("Create calendar") {
                Task { await create() }
            }
            .buttonStyle(.bordered)
        }
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        await appModel.loadCalendars()
        isLoading = false
        if appModel.writableCalendars.isEmpty && appModel.authError != nil {
            errorMessage = appModel.authError
        }
    }

    private func create() async {
        isLoading = true
        errorMessage = nil
        do {
            try await appModel.createCalendar(named: newCalendarName)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

#Preview("Join calendar") {
    CalendarSetupView(onContinue: {})
        .environment(AppModel.previewCalendarSetup())
}

#Preview("No calendar selected") {
    CalendarSetupView(onContinue: {})
        .environment(AppModel.previewOnboarding())
}
