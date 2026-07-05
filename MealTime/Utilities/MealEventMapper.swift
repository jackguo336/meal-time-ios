import Foundation

enum MealEventMapper {
    private static let mealTypeKey = "mealType"
    private static let lateKey = "mealTimeLate"

    nonisolated static let defaultDurationMinutes = 30

    static func mealType(from dto: CalendarEventDTO) -> MealType? {
        if let raw = dto.extendedProperties?.private?[mealTypeKey],
           let type = MealType(rawValue: raw) {
            return type
        }
        guard let summary = dto.summary?.lowercased() else { return nil }
        if summary.contains("breakfast") { return .breakfast }
        if summary.contains("lunch") { return .lunch }
        if summary.contains("dinner") { return .dinner }
        return nil
    }

    static func lateEmails(from dto: CalendarEventDTO) -> Set<String> {
        guard let json = dto.extendedProperties?.private?[lateKey],
              let data = json.data(using: .utf8),
              let emails = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }
        return Set(emails)
    }

    static func map(
        dto: CalendarEventDTO,
        calendarId: String,
        fallbackTimeZone: TimeZone = .current
    ) -> MealEvent? {
        guard let id = dto.id,
              let mealType = mealType(from: dto),
              let startTime = parseDateTime(dto.start, fallbackTimeZone: fallbackTimeZone),
              let endTime = parseDateTime(dto.end, fallbackTimeZone: fallbackTimeZone) else {
            return nil
        }

        let originalStart = parseDateTime(dto.originalStartTime, fallbackTimeZone: fallbackTimeZone)
        let recurringId = dto.recurringEventId
        let isException: Bool = {
            guard recurringId != nil, let originalStart else { return false }
            return abs(startTime.timeIntervalSince(originalStart)) > 1
        }()

        let late = lateEmails(from: dto)
        let attendees = (dto.attendees ?? []).compactMap { mapAttendee($0, lateEmails: late) }

        return MealEvent(
            id: id,
            calendarId: calendarId,
            mealType: mealType,
            startTime: startTime,
            endTime: endTime,
            isRecurringInstance: recurringId != nil,
            recurringEventId: recurringId,
            originalStartTime: originalStart,
            isModifiedException: isException,
            attendees: attendees,
            lateEmails: late
        )
    }

    static func mapAttendee(_ dto: EventAttendee, lateEmails: Set<String>) -> Participant? {
        guard let email = dto.email else { return nil }
        let status = GoogleResponseStatus(rawValue: dto.responseStatus ?? "needsAction") ?? .needsAction
        return Participant(
            email: email,
            displayName: dto.displayName,
            googleStatus: status,
            isLate: lateEmails.contains(email.lowercased())
        )
    }

    static func parseDateTime(_ value: EventDateTime?, fallbackTimeZone: TimeZone) -> Date? {
        guard let value else { return nil }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let dateTime = value.dateTime {
            if let date = formatter.date(from: dateTime) { return date }
            formatter.formatOptions = [.withInternetDateTime]
            if let date = formatter.date(from: dateTime) { return date }
        }
        if let dateOnly = value.date {
            var calendar = Calendar.current
            if let tzId = value.timeZone, let tz = TimeZone(identifier: tzId) {
                calendar.timeZone = tz
            } else {
                calendar.timeZone = fallbackTimeZone
            }
            let parts = dateOnly.split(separator: "-").compactMap { Int($0) }
            if parts.count == 3 {
                var components = DateComponents()
                components.year = parts[0]
                components.month = parts[1]
                components.day = parts[2]
                return calendar.date(from: components)
            }
        }
        return nil
    }

    static func formatDateTime(_ date: Date, timeZone: TimeZone) -> EventDateTime {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = timeZone
        return EventDateTime(dateTime: formatter.string(from: date), date: nil, timeZone: timeZone.identifier)
    }

    static func encodeLateEmails(_ emails: Set<String>) -> String {
        let sorted = emails.sorted()
        guard let data = try? JSONEncoder().encode(sorted),
              let string = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return string
    }
}
