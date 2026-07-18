import Foundation

enum Weekday: Int, CaseIterable, Comparable, Hashable {
    case sunday = 1
    case monday = 2
    case tuesday = 3
    case wednesday = 4
    case thursday = 5
    case friday = 6
    case saturday = 7

    static func from(date: Date, calendar: Calendar = .current) -> Weekday {
        let component = calendar.component(.weekday, from: date)
        return Weekday(rawValue: component) ?? .monday
    }

    var rruleCode: String {
        switch self {
        case .sunday: "SU"
        case .monday: "MO"
        case .tuesday: "TU"
        case .wednesday: "WE"
        case .thursday: "TH"
        case .friday: "FR"
        case .saturday: "SA"
        }
    }

    static func from(rruleCode: String) -> Weekday? {
        switch rruleCode.uppercased() {
        case "SU": return .sunday
        case "MO": return .monday
        case "TU": return .tuesday
        case "WE": return .wednesday
        case "TH": return .thursday
        case "FR": return .friday
        case "SA": return .saturday
        default: return nil
        }
    }

    var shortName: String {
        shortName(locale: .app)
    }

    func shortName(locale: Locale) -> String {
        var calendar = Calendar.current
        var components = DateComponents()
        components.weekday = rawValue
        let date = calendar.nextDate(
            after: Date(),
            matching: components,
            matchingPolicy: .nextTime
        ) ?? Date()
        return date.formatted(.dateTime.weekday(.abbreviated).locale(locale))
    }

    static func < (lhs: Weekday, rhs: Weekday) -> Bool {
        lhs.sortOrder < rhs.sortOrder
    }

    /// Monday-first ordering for schedule rows.
    var sortOrder: Int {
        switch self {
        case .monday: 0
        case .tuesday: 1
        case .wednesday: 2
        case .thursday: 3
        case .friday: 4
        case .saturday: 5
        case .sunday: 6
        }
    }
}

struct WeekDaySchedule: Identifiable {
    let date: Date
    let weekday: Weekday
    /// mealType → event for that calendar day
    let meals: [MealType: MealEvent]

    var id: Date { date }

    func event(for mealType: MealType) -> MealEvent? {
        meals[mealType]
    }
}

enum WeekRange {
  static func startOfWeek(containing date: Date, calendar: Calendar = .current) -> Date {
    var cal = calendar
    cal.firstWeekday = 2 // Monday
    let components = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
    return cal.date(from: components) ?? date
  }

  static func endOfWeek(start: Date, calendar: Calendar = .current) -> Date {
    calendar.date(byAdding: .day, value: 7, to: start) ?? start
  }

  static func daysInWeek(start: Date, calendar: Calendar = .current) -> [Date] {
    (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
  }
}
