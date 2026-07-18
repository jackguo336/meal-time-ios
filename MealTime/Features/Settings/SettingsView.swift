import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var appModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    MealTimeListSection(title: "Account") {
                        if let email = appModel.settings.userEmail {
                            LabeledContent("Signed in", value: email)
                                .mealTimeListSectionRow()
                            MealTimeListSectionDivider()
                        }
                        Button("Sign out", role: .destructive) {
                            appModel.signOut()
                        }
                        .buttonStyle(.plain)
                        .mealTimeListSectionRow()
                    }

                    MealTimeListSection(title: "MealTime calendar") {
                        NavigationLink {
                            CalendarSettingsView()
                        } label: {
                            Text(appModel.settings.selectedCalendarName ?? String.appLocalized("Choose calendar"))
                        }
                        .mealTimeListSectionRow()
                    }

                    MealTimeListSection(title: "Default meals") {
                        NavigationLink {
                            DefaultMealsSetupView {
                                Task { await appModel.refreshAll() }
                            }
                        } label: {
                            Text("Set up default meal times")
                        }
                        .mealTimeListSectionRow()
                    }

                    MealTimeListSection(title: "Language") {
                        Picker("Language", selection: Bindable(appModel.settings).appLanguage) {
                            ForEach(AppLanguage.allCases) { language in
                                Text(language.displayName).tag(language)
                            }
                        }
                        .pickerStyle(.menu)
                        .mealTimeListSectionRow()
                    }

                    MealTimeListSection(title: "Time") {
                        Picker("Time format", selection: Bindable(appModel.settings).timeFormat) {
                            ForEach(TimeFormat.allCases) { format in
                                Text(format.displayName).tag(format)
                            }
                        }
                        .pickerStyle(.menu)
                        .mealTimeListSectionRow()
                    }

                    MealTimeListSection(title: "About") {
                        Link("Google Cloud setup", destination: URL(string: "https://developers.google.com/calendar/api/guides/overview")!)
                            .mealTimeListSectionRow()
                        MealTimeListSectionDivider()
                        Text("Bundle ID: com.jackg.MealTime")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .mealTimeListSectionRow()
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .mealTimeScrollStyle()
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

#Preview {
    SettingsView()
        .environment(AppModel.previewMainApp())
}
