import SwiftUI

struct DefaultMealsSetupView: View {
    @Environment(AppModel.self) private var appModel
    let onFinish: () -> Void

    @State private var breakfast = defaultTime(hour: 8)
    @State private var lunch = defaultTime(hour: 12, minute: 30)
    @State private var dinner = defaultTime(hour: 18)
    @State private var isSaving = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Set up default meal times")
                .font(.title2)
            Text("Creates a weekly breakfast, lunch, and dinner for each day on your MealTime calendar. You can skip and configure later.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            DatePicker("Breakfast", selection: $breakfast, displayedComponents: .hourAndMinute)
            DatePicker("Lunch", selection: $lunch, displayedComponents: .hourAndMinute)
            DatePicker("Dinner", selection: $dinner, displayedComponents: .hourAndMinute)

            if let errorMessage {
                Text(errorMessage).foregroundStyle(.red).font(.footnote)
            }

            Spacer()

            Button("Set up meals") {
                Task { await save() }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isSaving)
            .frame(maxWidth: .infinity)

            Button("Skip for now", action: onFinish)
                .frame(maxWidth: .infinity)
        }
        .padding()
    }

    private func save() async {
        isSaving = true
        errorMessage = nil
        do {
            try await appModel.scheduleService.setupDefaultMeals(
                breakfast: breakfast,
                lunch: lunch,
                dinner: dinner
            )
            onFinish()
        } catch {
            errorMessage = error.localizedDescription
        }
        isSaving = false
    }

    private static func defaultTime(hour: Int, minute: Int = 0) -> Date {
        var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        components.hour = hour
        components.minute = minute
        return Calendar.current.date(from: components) ?? Date()
    }
}

#Preview {
    DefaultMealsSetupView(onFinish: {})
        .environment(AppModel.previewCalendarSetup())
}
