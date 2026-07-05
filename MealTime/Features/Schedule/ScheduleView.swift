import SwiftUI

struct ScheduleView: View {
    @Environment(AppModel.self) private var appModel
    @State private var showDatePicker = false
    @State private var selectedEdit: MealEditContext?
    @State private var pickerDate = Date()

    var body: some View {
        @Bindable var appModel = appModel
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    WeekNavigationBar(weekStart: $appModel.weekStart, showDatePicker: $showDatePicker)
                    if appModel.scheduleService.isLoading && appModel.weekSchedule.isEmpty {
                        ProgressView()
                    } else {
                        WeekScheduleGridView(
                            week: appModel.weekSchedule,
                            onSelect: { selectedEdit = $0 },
                            onCreate: { date, mealType in
                                selectedEdit = MealEditContext(mode: .create(date: date, mealType: mealType))
                            }
                        )
                        .padding(.horizontal)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .top)
                .containerRelativeFrame(.vertical, count: 1, span: 1, spacing: 0, alignment: .top)
            }
            .mealTimeScrollStyle()
            .refreshableTask {
                await appModel.refreshWeek(showLoading: false)
            }
            .navigationTitle("Schedule")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedEdit) { context in
                MealEditSheet(context: context) {
                    selectedEdit = nil
                    Task { await appModel.refreshAll() }
                }
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showDatePicker) {
                NavigationStack {
                    DatePicker("Jump to week", selection: $pickerDate, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .padding()
                        .navigationTitle("Select week")
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") {
                                    appModel.weekStart = WeekRange.startOfWeek(containing: pickerDate)
                                    showDatePicker = false
                                    Task { await appModel.refreshWeek() }
                                }
                            }
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel") { showDatePicker = false }
                            }
                        }
                }
                .presentationDetents([.medium, .large])
            }
            .onChange(of: appModel.weekStart) { _, _ in
                Task { await appModel.refreshWeek() }
            }
            .task { await appModel.refreshWeek() }
        }
    }
}

#Preview {
    ScheduleView()
        .environment(AppModel.previewMainApp())
}
