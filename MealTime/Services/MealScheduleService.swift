import Foundation
import os

@MainActor
@Observable
final class MealScheduleService {
    private let calendar = GoogleCalendarClient()
    private let logger = Logger(subsystem: "com.jackg.MealTime", category: "MealSchedule")
    private let recurringMealManager: RecurringMealEventManager
    private let settings = AppSettings.shared

    var isLoading = false
    var lastError: String?

    init() {
        recurringMealManager = RecurringMealEventManager(calendar: calendar)
    }

    var calendarId: String? { settings.selectedCalendarId }

    func weekSchedule(for weekStart: Date, trackLoading: Bool = true) async throws -> [WeekDaySchedule] {
        guard let calendarId else { throw CalendarAPIError.missingData }
        if trackLoading {
            isLoading = true
            defer { isLoading = false }
        }
        let start = WeekRange.startOfWeek(containing: weekStart)
        let end = WeekRange.endOfWeek(start: start)
        let dtos = try await calendar.listEvents(
            calendarId: calendarId,
            timeMin: start,
            timeMax: end,
            singleEvents: true
        )
        logFetchedEvents(dtos)
        let events = dtos.compactMap { MealEventMapper.map(dto: $0, calendarId: calendarId) }
        return buildWeekDays(weekStart: start, events: events)
    }

    func nextMeal() async throws -> MealEvent? {
        guard let calendarId else { throw CalendarAPIError.missingData }
        isLoading = true
        defer { isLoading = false }
        let now = Date()
        let end = Calendar.current.date(byAdding: .hour, value: 48, to: now) ?? now
        let dtos = try await calendar.listEvents(
            calendarId: calendarId,
            timeMin: now,
            timeMax: end,
            singleEvents: true
        )
        let events = dtos
            .compactMap { MealEventMapper.map(dto: $0, calendarId: calendarId) }
            .filter { $0.startTime > now }
            .sorted { $0.startTime < $1.startTime }
        return events.first
    }

    func updateMeal(
        context: MealEditContext,
        startTime: Date,
        scope: MealEditScope,
        durationMinutes: Int = MealEventMapper.defaultDurationMinutes
    ) async throws {
        guard let calendarId else { throw CalendarAPIError.missingData }
        isLoading = true
        defer { isLoading = false }

        switch context.mode {
        case .create(let date, let mealType):
            switch scope {
            case .thisOccurrenceOnly:
                try await insertOneOff(
                    calendarId: calendarId,
                    mealType: mealType,
                    date: date,
                    startTime: startTime,
                    durationMinutes: durationMinutes
                )
            case .everyWeekOnWeekday:
                let weekday = Weekday.from(date: date)
                try await recurringMealManager.updateRecurringMealSchedule(
                    calendarId: calendarId,
                    mealType: mealType,
                    weekday: weekday,
                    recurringEventId: nil,
                    newStartTime: combineDay(date: date, time: startTime),
                    durationMinutes: durationMinutes
                )
            }

        case .edit(let event):
            switch scope {
            case .thisOccurrenceOnly:
                let end = Calendar.current.date(byAdding: .minute, value: durationMinutes, to: startTime) ?? startTime
                let tz = TimeZone.current
                _ = try await calendar.patchEvent(
                    calendarId: calendarId,
                    eventId: event.id,
                    body: CalendarEventPatchRequest(
                        start: MealEventMapper.formatDateTime(startTime, timeZone: tz),
                        end: MealEventMapper.formatDateTime(end, timeZone: tz)
                    )
                )
            case .everyWeekOnWeekday:
                try await recurringMealManager.updateRecurringMealSchedule(
                    calendarId: calendarId,
                    mealType: event.mealType,
                    weekday: event.weekday,
                    recurringEventId: event.recurringEventId,
                    newStartTime: startTime,
                    durationMinutes: durationMinutes
                )
            }
        }
    }

    func resetToRecurringTime(_ event: MealEvent) async throws {
        guard let calendarId else { throw CalendarAPIError.missingData }
        guard event.isModifiedException, let originalStart = event.originalStartTime else { return }
        isLoading = true
        defer { isLoading = false }

        // Deleting a recurring instance cancels that occurrence (EXDATE), leaving an empty slot.
        // Restore the series time by patching start/end back to the original schedule.
        let durationMinutes = Int(event.endTime.timeIntervalSince(event.startTime) / 60)
        let end = Calendar.current.date(byAdding: .minute, value: durationMinutes, to: originalStart) ?? originalStart
        let tz = TimeZone.current
        _ = try await calendar.patchEvent(
            calendarId: calendarId,
            eventId: event.id,
            body: CalendarEventPatchRequest(
                start: MealEventMapper.formatDateTime(originalStart, timeZone: tz),
                end: MealEventMapper.formatDateTime(end, timeZone: tz)
            )
        )
    }

    func setRSVP(for event: MealEvent, email: String, status: GoogleResponseStatus) async throws {
        guard let calendarId else { throw CalendarAPIError.missingData }
        var attendees = event.attendees.map {
            EventAttendeePatch(email: $0.email, responseStatus: $0.email.lowercased() == email.lowercased() ? status.rawValue : $0.googleStatus.rawValue)
        }
        if !attendees.contains(where: { $0.email.lowercased() == email.lowercased() }) {
            attendees.append(EventAttendeePatch(email: email, responseStatus: status.rawValue))
        }
        _ = try await calendar.patchEvent(
            calendarId: calendarId,
            eventId: event.id,
            body: CalendarEventPatchRequest(attendees: attendees)
        )
    }

    func setLate(for event: MealEvent, email: String, isLate: Bool) async throws {
        guard let calendarId else { throw CalendarAPIError.missingData }
        var late = event.lateEmails
        if isLate {
            late.insert(email.lowercased())
        } else {
            late.remove(email.lowercased())
        }
        var attendees: [EventAttendeePatch]?
        if !event.attendees.contains(where: { $0.email.lowercased() == email.lowercased() }) {
            attendees = event.attendees.map {
                EventAttendeePatch(email: $0.email, responseStatus: $0.googleStatus.rawValue)
            }
            attendees?.append(EventAttendeePatch(email: email, responseStatus: GoogleResponseStatus.accepted.rawValue))
        }
        let patch = ExtendedPropertiesPatch(private: [
            "mealType": event.mealType.rawValue,
            "mealTimeLate": MealEventMapper.encodeLateEmails(late)
        ])
        _ = try await calendar.patchEvent(
            calendarId: calendarId,
            eventId: event.id,
            body: CalendarEventPatchRequest(attendees: attendees, extendedProperties: patch)
        )
    }

    func setupDefaultMeals(
        breakfast: Date,
        lunch: Date,
        dinner: Date
    ) async throws {
        guard let calendarId else { throw CalendarAPIError.missingData }
        let recurringMeals = try await recurringMealManager.fetchRecurringMeals(calendarId: calendarId)
        let tz = TimeZone.current
        let defaults: [(MealType, Date)] = [(.breakfast, breakfast), (.lunch, lunch), (.dinner, dinner)]
        for weekday in RRULEParser.allWeekdays {
            for (mealType, time) in defaults {
                let alreadyExists = recurringMeals.contains {
                    $0.mealType == mealType && $0.weekdays.contains(weekday)
                }
                guard !alreadyExists else { continue }
                try await recurringMealManager.createRecurringMealEvent(
                    calendarId: calendarId,
                    mealType: mealType,
                    weekday: weekday,
                    startTime: timeOnToday(time),
                    timeZone: tz
                )
            }
        }
    }

    func listWritableCalendars() async throws -> [CalendarListEntry] {
        try await calendar.listWritableCalendars()
    }

    func calendarMembers() async throws -> [CalendarMember] {
        guard let calendarId else { throw CalendarAPIError.missingData }
        return try await calendar.listCalendarMembers(calendarId: calendarId)
    }

    func createMealCalendar(name: String) async throws -> CalendarListEntry {
        try await calendar.createCalendar(summary: name)
    }

    // MARK: - Private

    private func logFetchedEvents(_ dtos: [CalendarEventDTO]) {
        guard !dtos.isEmpty else {
            logger.debug("Week events: none")
            return
        }
        let rows = dtos.map { dto in
            let name = dto.summary ?? "(untitled)"
            let startText: String
            if let start = MealEventMapper.parseDateTime(dto.start, fallbackTimeZone: .current) {
                startText = start.formatted(.dateTime.year().month().day().hour().minute())
            } else {
                startText = dto.start?.dateTime ?? dto.start?.date ?? "?"
            }
            let id = String((dto.id ?? "?").prefix(10))
            return "\(startText) — \(name) [\(id)]"
        }
        logger.debug("Week events (\(dtos.count)):\n\(rows.joined(separator: "\n"), privacy: .public)")
    }

    private func buildWeekDays(weekStart: Date, events: [MealEvent]) -> [WeekDaySchedule] {
        let days = WeekRange.daysInWeek(start: weekStart)
        let calendar = Calendar.current
        return days.map { date in
            let dayEvents = events.filter { calendar.isDate($0.startTime, inSameDayAs: date) }
            var meals: [MealType: MealEvent] = [:]
            for event in dayEvents {
                meals[event.mealType] = event
            }
            return WeekDaySchedule(
                date: date,
                weekday: Weekday.from(date: date),
                meals: meals
            )
        }
    }

    private func insertOneOff(
        calendarId: String,
        mealType: MealType,
        date: Date,
        startTime: Date,
        durationMinutes: Int
    ) async throws {
        let start = combineDay(date: date, time: startTime)
        let end = Calendar.current.date(byAdding: .minute, value: durationMinutes, to: start) ?? start
        let tz = TimeZone.current
        let body = CalendarEventInsertRequest(
            summary: mealType.displayName,
            start: MealEventMapper.formatDateTime(start, timeZone: tz),
            end: MealEventMapper.formatDateTime(end, timeZone: tz),
            extendedProperties: ExtendedPropertiesPatch(private: [
                "mealType": mealType.rawValue,
                "mealTimeLate": "[]"
            ])
        )
        _ = try await calendar.insertEvent(calendarId: calendarId, body: body)
    }

    private func combineDay(date: Date, time: Date) -> Date {
        let calendar = Calendar.current
        let day = calendar.dateComponents([.year, .month, .day], from: date)
        let clock = calendar.dateComponents([.hour, .minute], from: time)
        var merged = DateComponents()
        merged.year = day.year
        merged.month = day.month
        merged.day = day.day
        merged.hour = clock.hour
        merged.minute = clock.minute
        return calendar.date(from: merged) ?? date
    }

    private func timeOnToday(_ time: Date) -> Date {
        combineDay(date: Date(), time: time)
    }
}
