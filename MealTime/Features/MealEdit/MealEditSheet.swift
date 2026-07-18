import SwiftUI

struct MealEditSheet: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.locale) private var locale
    let context: MealEditContext
    let onDismiss: () -> Void

    @State private var selectedTime: Date
    @State private var scope: MealEditScope = .everyWeekOnWeekday
    @State private var isSaving = false
    @State private var showResetConfirm = false
    @State private var errorMessage: String?

    init(context: MealEditContext, onDismiss: @escaping () -> Void) {
        self.context = context
        self.onDismiss = onDismiss
        switch context.mode {
        case .edit(let event):
            _selectedTime = State(initialValue: event.startTime)
        case .create(let date, _):
            var components = Calendar.current.dateComponents([.year, .month, .day], from: date)
            components.hour = 8
            components.minute = 0
            _selectedTime = State(initialValue: Calendar.current.date(from: components) ?? date)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Date") {
                    Text(context.date, format: .dateTime.weekday(.wide).month().day())
                }
                Section("Time") {
                    DatePicker("Meal time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                }
                Section("Apply to") {
                    Picker("Scope", selection: $scope) {
                        ForEach(MealEditScope.allCases) { option in
                            Text(scopeLabel(option)).tag(option)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
                if let event = context.existingEvent, event.isModifiedException {
                    Section {
                        Button("Reset to weekly time", role: .destructive) {
                            showResetConfirm = true
                        }
                    }
                }
                if let errorMessage {
                    Section {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(String.appLocalized("Edit \(context.mealType.displayName)"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onDismiss)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await save() }
                    }
                    .disabled(isSaving)
                }
            }
            .confirmationDialog(
                "Reset to the recurring time for this weekday?",
                isPresented: $showResetConfirm,
                titleVisibility: .visible
            ) {
                Button("Reset", role: .destructive) {
                    Task { await reset() }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private func scopeLabel(_ scope: MealEditScope) -> String {
        let weekday = Weekday.from(date: context.date).shortName(locale: locale)
        let dateStr = context.date.formatted(.dateTime.month().day().locale(locale))
        switch scope {
        case .thisOccurrenceOnly:
            return String.appLocalized("Only \(weekday) \(dateStr)")
        case .everyWeekOnWeekday:
            return String.appLocalized("Every \(weekday)")
        }
    }

    private func save() async {
        isSaving = true
        errorMessage = nil
        do {
            try await appModel.scheduleService.updateMeal(
                context: context,
                startTime: selectedTime,
                scope: scope
            )
            onDismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
        isSaving = false
    }

    private func reset() async {
        guard let event = context.existingEvent else { return }
        isSaving = true
        do {
            try await appModel.scheduleService.resetToRecurringTime(event)
            onDismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
        isSaving = false
    }
}

#Preview("Edit meal") {
    MealEditSheet(context: PreviewFixtures.editContext, onDismiss: {})
        .environment(AppModel.previewMainApp())
}

#Preview("Create meal") {
    MealEditSheet(context: PreviewFixtures.createContext, onDismiss: {})
        .environment(AppModel.previewMainApp())
}
