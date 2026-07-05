import Foundation

enum RRULEParser {
    static let allWeekdays: [Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]

    static func weekdays(from recurrence: [String]?) -> [Weekday] {
        guard let recurrence else { return [] }
        for rule in recurrence where rule.hasPrefix("RRULE:") {
            if let byday = extractBYDAY(from: rule) {
                return byday.compactMap { Weekday.from(rruleCode: $0) }.sorted()
            }
        }
        return []
    }

    static func makeWeeklyRule(weekdays: [Weekday]) -> String {
        let codes = weekdays.sorted().map(\.rruleCode).joined(separator: ",")
        return "RRULE:FREQ=WEEKLY;BYDAY=\(codes)"
    }

    static func extractBYDAY(from rrule: String) -> [String]? {
        guard let range = rrule.range(of: "BYDAY=") else { return nil }
        let suffix = rrule[range.upperBound...]
        let end = suffix.firstIndex(where: { $0 == ";" || $0 == "\n" }) ?? suffix.endIndex
        return suffix[..<end].split(separator: ",").map(String.init)
    }

    static func remove(weekday: Weekday, from weekdays: [Weekday]) -> [Weekday] {
        weekdays.filter { $0 != weekday }
    }

    static func add(weekday: Weekday, to weekdays: [Weekday]) -> [Weekday] {
        Array(Set(weekdays + [weekday])).sorted()
    }
}
