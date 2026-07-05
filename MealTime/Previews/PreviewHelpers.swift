import Foundation
import SwiftUI

// MARK: - Fixtures

enum PreviewFixtures {
    static let previewCalendarId = "preview-calendar-id"
    static let selfEmail = "you@example.com"

    static var calendars: [CalendarListEntry] {
        [
            CalendarListEntry(id: previewCalendarId, summary: "Family Meals", accessRole: "owner"),
            CalendarListEntry(id: "preview-calendar-2", summary: "Household", accessRole: "writer"),
        ]
    }

    static var participants: [Participant] {
        [
            Participant(email: selfEmail, displayName: "You", googleStatus: .accepted, isLate: false),
            Participant(email: "alex@example.com", displayName: "Alex", googleStatus: .accepted, isLate: false),
            Participant(email: "sam@example.com", displayName: "Sam", googleStatus: .declined, isLate: false),
            Participant(email: "jordan@example.com", displayName: "Jordan", googleStatus: .needsAction, isLate: false),
            Participant(email: "riley@example.com", displayName: "Riley", googleStatus: .accepted, isLate: true),
        ]
    }

    static var calendarMembers: [CalendarMember] {
        participants.map { CalendarMember(email: $0.email, displayName: $0.displayName) }
            + [CalendarMember(email: "taylor@example.com", displayName: "Taylor")]
    }

    static func meal(
        id: String = "preview-meal-1",
        mealType: MealType = .dinner,
        startTime: Date,
        durationMinutes: Int = 60,
        isModifiedException: Bool = false,
        originalStartTime: Date? = nil,
        attendees: [Participant] = participants
    ) -> MealEvent {
        let end = Calendar.current.date(byAdding: .minute, value: durationMinutes, to: startTime) ?? startTime
        return MealEvent(
            id: id,
            calendarId: previewCalendarId,
            mealType: mealType,
            startTime: startTime,
            endTime: end,
            isRecurringInstance: true,
            recurringEventId: "preview-series-\(mealType.rawValue)",
            originalStartTime: originalStartTime ?? startTime,
            isModifiedException: isModifiedException,
            attendees: attendees,
            lateEmails: Set(attendees.filter(\.isLate).map(\.email))
        )
    }

    static var upcomingDinner: MealEvent {
        let start = Calendar.current.date(byAdding: .hour, value: 2, to: Date()) ?? Date()
        return meal(mealType: .dinner, startTime: start)
    }

    static var modifiedLunch: MealEvent {
        let start = timeToday(hour: 12, minute: 45)
        return meal(
            id: "preview-meal-lunch",
            mealType: .lunch,
            startTime: start,
            isModifiedException: true
        )
    }

    static var weekSchedule: [WeekDaySchedule] {
        let weekStart = WeekRange.startOfWeek(containing: Date())
        return WeekRange.daysInWeek(start: weekStart).map { date in
            let weekday = Weekday.from(date: date)
            var meals: [MealType: MealEvent] = [:]
            if weekday != .sunday {
                meals[.breakfast] = meal(
                    id: "preview-\(weekday)-breakfast",
                    mealType: .breakfast,
                    startTime: time(on: date, hour: 8),
                    attendees: []
                )
            }
            if weekday == .wednesday {
                meals[.lunch] = meal(
                    id: "preview-wed-lunch",
                    mealType: .lunch,
                    startTime: time(on: date, hour: 12, minute: 45),
                    isModifiedException: true,
                    originalStartTime: time(on: date, hour: 12, minute: 30),
                    attendees: []
                )
            } else if weekday != .saturday {
                meals[.lunch] = meal(
                    id: "preview-\(weekday)-lunch",
                    mealType: .lunch,
                    startTime: time(on: date, hour: 12, minute: 30),
                    attendees: []
                )
            }
            if [.monday, .wednesday, .friday].contains(weekday) {
                meals[.dinner] = meal(
                    id: "preview-\(weekday)-dinner",
                    mealType: .dinner,
                    startTime: time(on: date, hour: 18),
                    attendees: []
                )
            }
            return WeekDaySchedule(date: date, weekday: weekday, meals: meals)
        }
    }

    static var editContext: MealEditContext {
        MealEditContext(mode: .edit(modifiedLunch))
    }

    static var createContext: MealEditContext {
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        return MealEditContext(mode: .create(date: tomorrow, mealType: .breakfast))
    }

    private static func timeToday(hour: Int, minute: Int = 0) -> Date {
        time(on: Date(), hour: hour, minute: minute)
    }

    private static func time(on date: Date, hour: Int, minute: Int = 0) -> Date {
        var components = Calendar.current.dateComponents([.year, .month, .day], from: date)
        components.hour = hour
        components.minute = minute
        return Calendar.current.date(from: components) ?? date
    }
}

// MARK: - AppModel

extension AppModel {
    /// Onboarding: signed-out appearance; calendar list prefilled so calendar step preview avoids an empty list.
    @MainActor
    static func previewOnboarding() -> AppModel {
        let model = AppModel()
        model.writableCalendars = PreviewFixtures.calendars
        return model
    }

    /// Calendar setup step with a selected calendar (Continue enabled).
    @MainActor
    static func previewCalendarSetup() -> AppModel {
        let model = previewOnboarding()
        if let first = model.writableCalendars.first {
            model.selectCalendar(first)
        }
        return model
    }

    /// Main app tabs: mock dashboard and week schedule (no Google API required for layout).
    @MainActor
    static func previewMainApp() -> AppModel {
        let model = AppModel()
        applyPreviewSessionSettings(to: model.settings)
        model.nextMeal = PreviewFixtures.upcomingDinner
        model.calendarMembers = PreviewFixtures.calendarMembers
        model.weekSchedule = PreviewFixtures.weekSchedule
        model.weekStart = WeekRange.startOfWeek(containing: Date())
        model.writableCalendars = PreviewFixtures.calendars
        if let first = model.writableCalendars.first {
            model.selectCalendar(first)
        }
        return model
    }

    @MainActor
    static func previewEmptyDashboard() -> AppModel {
        let model = previewMainApp()
        model.nextMeal = nil
        return model
    }

    private static func applyPreviewSessionSettings(to settings: AppSettings) {
        settings.userEmail = PreviewFixtures.selfEmail
        settings.selectedCalendarId = PreviewFixtures.previewCalendarId
        settings.selectedCalendarName = "Family Meals"
        settings.isOnboardingComplete = true
    }
}