import SwiftUI

struct OnboardingView: View {
    @Environment(AppModel.self) private var appModel
    @State private var step: Step = .signIn

    enum Step {
        case signIn
        case calendar
        case defaultMeals
    }

    var body: some View {
        NavigationStack {
            Group {
                switch step {
                case .signIn:
                    signInStep
                case .calendar:
                    CalendarSetupView(onContinue: { step = .defaultMeals })
                case .defaultMeals:
                    DefaultMealsSetupView(onFinish: {
                        appModel.completeOnboarding()
                    })
                }
            }
            .navigationTitle("MealTime")
            .navigationBarTitleDisplayMode(.large)
        }
        .onChange(of: appModel.isSignedIn) { _, signedIn in
            if signedIn, step == .signIn {
                step = .calendar
            }
        }
    }

    private var signInStep: some View {
        VStack(spacing: 24) {
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.tint)
            Text("Schedule meals with your household")
                .font(.title3)
                .multilineTextAlignment(.center)
            if let error = appModel.authError {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
            Button("Sign in with Google") {
                Task { await appModel.signIn() }
            }
            .buttonStyle(.borderedProminent)
            if appModel.isSignedIn {
                Button("Continue") { step = .calendar }
                    .buttonStyle(.bordered)
            }
            Text("Requires GoogleService-Info.plist — see Docs/GCP_SETUP.md")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

#Preview {
    OnboardingView()
        .environment(AppModel.previewOnboarding())
}
