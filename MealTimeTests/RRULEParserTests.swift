import Testing
@testable import MealTime

struct RRULEParserTests {
    @Test func parsesBYDAY() {
        let days = RRULEParser.weekdays(from: ["RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE"])
        #expect(days == [.monday, .tuesday, .wednesday])
    }

    @Test func makeWeeklyRule() {
        let rule = RRULEParser.makeWeeklyRule(weekdays: [.friday, .monday])
        #expect(rule == "RRULE:FREQ=WEEKLY;BYDAY=MO,FR")
    }

    @Test func addAndRemoveWeekday() {
        let added = RRULEParser.add(weekday: .tuesday, to: [.monday])
        #expect(added == [.monday, .tuesday])
        let removed = RRULEParser.remove(weekday: .tuesday, from: added)
        #expect(removed == [.monday])
    }
}
