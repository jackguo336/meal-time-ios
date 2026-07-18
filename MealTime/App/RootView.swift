import SwiftUI

enum MainTab: Hashable {
    case dashboard
    case schedule
    case settings
}

struct RootView: View {
    @State private var appModel = AppModel()
    /// Kept outside the language `.id` remount so changing language does not reset the tab.
    @State private var selectedTab: MainTab = .dashboard

    var body: some View {
        @Bindable var appModel = appModel
        let language = appModel.settings.appLanguage
        ZStack {
            MealTimeTheme.background.ignoresSafeArea()
            Group {
                if appModel.isSignedIn,
                   appModel.settings.hasSelectedCalendar,
                   appModel.settings.isOnboardingComplete {
                    MainTabView(selection: $selectedTab)
                } else {
                    OnboardingView()
                }
            }
            .id(language.id)
        }
        .environment(appModel)
        .environment(\.locale, language.resolvedLocale)
        .task {
            await appModel.bootstrap()
        }
    }
}

struct MainTabView: View {
  @Binding var selection: MainTab

  var body: some View {
    TabView(selection: $selection) {
      DashboardView()
        .tabItem { Label("Dashboard", systemImage: "fork.knife") }
        .tag(MainTab.dashboard)
      ScheduleView()
        .tabItem { Label("Schedule", systemImage: "calendar") }
        .tag(MainTab.schedule)
      SettingsView()
        .tabItem { Label("Settings", systemImage: "gearshape") }
        .tag(MainTab.settings)
    }
    .mealTimeTabStyle()
  }
}

#Preview("Onboarding") {
    RootView()
}

#Preview("Main tabs") {
    MainTabView(selection: .constant(.dashboard))
        .environment(AppModel.previewMainApp())
}
