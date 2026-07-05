import SwiftUI

struct RootView: View {
    @State private var appModel = AppModel()

    var body: some View {
        @Bindable var appModel = appModel
        ZStack {
            MealTimeTheme.background.ignoresSafeArea()
            Group {
                if appModel.isSignedIn,
                   appModel.settings.hasSelectedCalendar,
                   appModel.settings.isOnboardingComplete {
                    MainTabView()
                } else {
                    OnboardingView()
                }
            }
        }
        .environment(appModel)
        .task {
            await appModel.bootstrap()
        }
    }
}

struct MainTabView: View {
  @Environment(AppModel.self) private var appModel

  var body: some View {
    TabView {
      DashboardView()
        .tabItem { Label("Dashboard", systemImage: "fork.knife") }
      ScheduleView()
        .tabItem { Label("Schedule", systemImage: "calendar") }
      SettingsView()
        .tabItem { Label("Settings", systemImage: "gearshape") }
    }
    .mealTimeTabStyle()
  }
}

#Preview("Onboarding") {
    RootView()
}

#Preview("Main tabs") {
    MainTabView()
        .environment(AppModel.previewMainApp())
}
