import Foundation

struct MealEvent: Identifiable, Equatable {
    let id: String
    let calendarId: String
    let mealType: MealType
    let startTime: Date
    let endTime: Date
    let isRecurringInstance: Bool
    let recurringEventId: String?
    let originalStartTime: Date?
    let isModifiedException: Bool
    var attendees: [Participant]
    var lateEmails: Set<String>

    var weekday: Weekday {
        Weekday.from(date: startTime, calendar: .current)
    }
}

/// Selection for meal edit sheet (existing event or empty slot).
struct MealEditContext: Identifiable {
    enum Mode {
        case edit(MealEvent)
        case create(date: Date, mealType: MealType)
    }

    let mode: Mode

    var id: String {
        switch mode {
        case .edit(let event): event.id
        case .create(let date, let mealType):
            "create-\(date.timeIntervalSince1970)-\(mealType.rawValue)"
        }
    }

    var mealType: MealType {
        switch mode {
        case .edit(let event): event.mealType
        case .create(_, let mealType): mealType
        }
    }

    var date: Date {
        switch mode {
        case .edit(let event): event.startTime
        case .create(let date, _): date
        }
    }

    var existingEvent: MealEvent? {
        if case .edit(let event) = mode { return event }
        return nil
    }
}

enum MealEditScope: String, CaseIterable, Identifiable {
    case thisOccurrenceOnly
    case everyWeekOnWeekday

    var id: String { rawValue }

    var label: String {
        switch self {
        case .thisOccurrenceOnly:
            String(localized: "This day only", comment: "Meal edit scope")
        case .everyWeekOnWeekday:
            String(localized: "Every week on this weekday", comment: "Meal edit scope")
        }
    }
}
