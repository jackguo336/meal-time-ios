import SwiftUI

struct DashboardView: View {
    @Environment(AppModel.self) private var appModel

    var body: some View {
        NavigationStack {
            ScrollView {
                Group {
                    if appModel.scheduleService.isLoading && appModel.nextMeal == nil {
                        ProgressView("Loading…")
                            .frame(maxWidth: .infinity, minHeight: 240)
                    } else if let meal = appModel.nextMeal {
                        VStack(alignment: .leading, spacing: 24) {
                            NextMealHeaderView(event: meal)
                            SelfParticipantActionsView(
                                event: meal,
                                onRSVP: { email, status in
                                    try? await appModel.scheduleService.setRSVP(for: meal, email: email, status: status)
                                    await appModel.refreshDashboard()
                                },
                                onLate: { email, isLate in
                                    try? await appModel.scheduleService.setLate(for: meal, email: email, isLate: isLate)
                                    await appModel.refreshDashboard()
                                }
                            )
                            ParticipantListView(event: meal, calendarMembers: appModel.calendarMembers)
                        }
                    } else {
                        ContentUnavailableView(
                            "No upcoming meals",
                            systemImage: "fork.knife",
                            description: Text("Add meals on the Schedule tab.")
                        )
                        .frame(maxWidth: .infinity, minHeight: 240)
                    }
                }
                .padding()
            }
            .mealTimeScrollStyle()
            .refreshable { await appModel.refreshDashboard() }
            .task { await appModel.refreshDashboard() }
            .alert(
                "Error",
                isPresented: Binding(
                    get: { appModel.authError != nil },
                    set: { if !$0 { appModel.authError = nil } }
                )
            ) {
                Button("OK") { appModel.authError = nil }
            } message: {
                Text(appModel.authError ?? "")
            }
        }
    }
}

#Preview("With next meal") {
    DashboardView()
        .environment(AppModel.previewMainApp())
}

#Preview("Empty") {
    DashboardView()
        .environment(AppModel.previewEmptyDashboard())
}
