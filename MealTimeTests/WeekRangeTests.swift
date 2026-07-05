import Testing
import Foundation
@testable import MealTime

struct WeekRangeTests {
    @Test func startOfWeekIsMonday() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2
        var components = DateComponents()
        components.year = 2026
        components.month = 5
        components.day = 30 // Saturday
        let saturday = calendar.date(from: components)!
        let start = WeekRange.startOfWeek(containing: saturday, calendar: calendar)
        let weekday = calendar.component(.weekday, from: start)
        #expect(weekday == 2) // Monday
    }

    @Test func daysInWeekCount() {
        let start = Date()
        let days = WeekRange.daysInWeek(start: start)
        #expect(days.count == 7)
    }
}
