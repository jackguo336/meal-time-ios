//
//  MealTimeApp.swift
//  MealTime
//

import SwiftUI
import GoogleSignIn

@main
struct MealTimeApp: App {
    init() {
        MealTimeTheme.configureAppearance()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .background(MealTimeTheme.background)
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
