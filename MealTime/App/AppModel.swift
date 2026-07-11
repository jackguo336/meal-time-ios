import Foundation
import UIKit

@MainActor
@Observable
final class AppModel {
    let auth = GoogleAuthService.shared
    let settings = AppSettings.shared
    let scheduleService = MealScheduleService()

    var authError: String?
    var weekStart: Date = WeekRange.startOfWeek(containing: Date())
    var weekSchedule: [WeekDaySchedule] = []
    var nextMeal: MealEvent?
    var calendarMembers: [CalendarMember] = []
    var writableCalendars: [CalendarListEntry] = []

    private(set) var isSignedIn = false

    func bootstrap() async {
        do {
            try await auth.configure()
            refreshSignedInState()
            authError = nil
        } catch {
            authError = error.localizedDescription
        }
    }

    func signIn() async {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first?.rootViewController else {
            authError = String(localized: "Unable to present sign-in.", comment: "Sign-in error")
            return
        }
        do {
            try await auth.signIn(presenting: root)
            refreshSignedInState()
            authError = nil
        } catch {
            authError = error.localizedDescription
        }
    }

    func signOut() {
        auth.signOut()
        refreshSignedInState()
        weekSchedule = []
        nextMeal = nil
        calendarMembers = []
    }

    private func refreshSignedInState() {
        isSignedIn = auth.isSignedIn
    }

    func loadCalendars() async {
        do {
            writableCalendars = try await scheduleService.listWritableCalendars()
        } catch {
            authError = error.localizedDescription
        }
    }

    func selectCalendar(_ entry: CalendarListEntry) {
        settings.selectedCalendarId = entry.id
        settings.selectedCalendarName = entry.summary ?? String(localized: "Calendar", comment: "Fallback calendar name")
    }

    func createCalendar(named name: String) async throws {
        let created = try await scheduleService.createMealCalendar(name: name)
        selectCalendar(created)
    }

    func completeOnboarding() {
        settings.isOnboardingComplete = true
    }

    func refreshWeek(showLoading: Bool? = nil) async {
        let trackLoading = showLoading ?? weekSchedule.isEmpty
        do {
            weekSchedule = try await scheduleService.weekSchedule(
                for: weekStart,
                trackLoading: trackLoading
            )
            authError = nil
        } catch is CancellationError {
            return
        } catch let error as URLError where error.code == .cancelled {
            return
        } catch {
            authError = error.localizedDescription
        }
    }

    func refreshDashboard() async {
        do {
            async let meal = scheduleService.nextMeal()
            async let members = scheduleService.calendarMembers()
            nextMeal = try await meal
            calendarMembers = try await members
            authError = nil
        } catch {
            authError = error.localizedDescription
        }
    }

    func refreshAll() async {
        await refreshWeek()
        await refreshDashboard()
    }
}
