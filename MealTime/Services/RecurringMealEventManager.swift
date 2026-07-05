import Foundation

/// A recurring meal event in Google Calendar (one meal type on one or more weekdays).
struct RecurringMeal: Identifiable {
    let id: String
    let mealType: MealType
    let weekdays: [Weekday]
    let startTime: Date
    let endTime: Date
    let timeZone: TimeZone
    let attendees: [EventAttendeePatch]
    let lateEmails: Set<String>
    let summary: String
}

/// Loads and updates weekly recurring meal events on a calendar.
struct RecurringMealEventManager {
    let calendar: GoogleCalendarClient

    func fetchRecurringMeals(calendarId: String) async throws -> [RecurringMeal] {
        let now = Date()
        let rangeStart = Calendar.current.date(byAdding: .year, value: -1, to: now) ?? now
        let rangeEnd = Calendar.current.date(byAdding: .year, value: 2, to: now) ?? now
        let dtos = try await calendar.listEvents(
            calendarId: calendarId,
            timeMin: rangeStart,
            timeMax: rangeEnd,
            singleEvents: false
        )
        return dtos.compactMap { parseRecurringMeal(from: $0, calendarId: calendarId) }
    }

    func findRecurringMeal(
        mealType: MealType,
        weekday: Weekday,
        in recurringMeals: [RecurringMeal]
    ) -> RecurringMeal? {
        recurringMeals.first { $0.mealType == mealType && $0.weekdays.contains(weekday) }
    }

    func updateRecurringMealSchedule(
        calendarId: String,
        mealType: MealType,
        weekday: Weekday,
        recurringEventId: String?,
        newStartTime: Date,
        durationMinutes: Int = MealEventMapper.defaultDurationMinutes,
        timeZone: TimeZone = .current
    ) async throws {
        let eventId: String
        if let recurringEventId {
            eventId = recurringEventId
        } else {
            let recurringMeals = try await fetchRecurringMeals(calendarId: calendarId)
            guard let recurringMeal = findRecurringMeal(mealType: mealType, weekday: weekday, in: recurringMeals) else {
                throw CalendarAPIError.missingData
            }
            eventId = recurringMeal.id
        }

        let newEnd = Calendar.current.date(byAdding: .minute, value: durationMinutes, to: newStartTime) ?? newStartTime
        let anchor = nearestDateForWeekday(weekday, around: newStartTime, calendar: .current)
        let start = combineDateWithTime(on: anchor, from: newStartTime, timeZone: timeZone)
        let end = combineDateWithTime(on: anchor, from: newEnd, timeZone: timeZone)
        _ = try await calendar.patchEvent(
            calendarId: calendarId,
            eventId: eventId,
            body: CalendarEventPatchRequest(
                start: MealEventMapper.formatDateTime(start, timeZone: timeZone),
                end: MealEventMapper.formatDateTime(end, timeZone: timeZone)
            )
        )
    }

    func createRecurringMealEvent(
        calendarId: String,
        mealType: MealType,
        weekday: Weekday,
        startTime: Date,
        durationMinutes: Int = MealEventMapper.defaultDurationMinutes,
        timeZone: TimeZone = .current
    ) async throws {
        let rule = RRULEParser.makeWeeklyRule(weekdays: [weekday])
        let anchor = nearestDateForWeekday(weekday, around: startTime, calendar: .current)
        let start = combineDateWithTime(on: anchor, from: startTime, timeZone: timeZone)
        let end = Calendar.current.date(byAdding: .minute, value: durationMinutes, to: start) ?? start
        let body = CalendarEventInsertRequest(
            summary: mealType.displayName,
            start: MealEventMapper.formatDateTime(start, timeZone: timeZone),
            end: MealEventMapper.formatDateTime(end, timeZone: timeZone),
            recurrence: [rule],
            extendedProperties: ExtendedPropertiesPatch(private: [
                "mealType": mealType.rawValue,
                "mealTimeLate": "[]"
            ])
        )
        _ = try await calendar.insertEvent(calendarId: calendarId, body: body)
    }

    // MARK: - Mapping

    func parseRecurringMeal(from dto: CalendarEventDTO, calendarId: String) -> RecurringMeal? {
        guard let id = dto.id,
              let mealType = MealEventMapper.mealType(from: dto),
              dto.recurrence != nil,
              let start = MealEventMapper.parseDateTime(dto.start, fallbackTimeZone: .current),
              let end = MealEventMapper.parseDateTime(dto.end, fallbackTimeZone: .current) else {
            return nil
        }
        let weekdays = RRULEParser.weekdays(from: dto.recurrence)
        guard !weekdays.isEmpty else { return nil }
        let tz = TimeZone(identifier: dto.start?.timeZone ?? "") ?? .current
        let attendees = (dto.attendees ?? []).compactMap { att -> EventAttendeePatch? in
            guard let email = att.email else { return nil }
            return EventAttendeePatch(email: email, responseStatus: att.responseStatus)
        }
        return RecurringMeal(
            id: id,
            mealType: mealType,
            weekdays: weekdays,
            startTime: start,
            endTime: end,
            timeZone: tz,
            attendees: attendees,
            lateEmails: MealEventMapper.lateEmails(from: dto),
            summary: dto.summary ?? mealType.displayName
        )
    }

    private func combineDateWithTime(on date: Date, from timeTemplate: Date, timeZone: TimeZone) -> Date {
        var calendar = Calendar.current
        calendar.timeZone = timeZone
        let day = calendar.dateComponents([.year, .month, .day], from: date)
        let timeOfDay = calendar.dateComponents([.hour, .minute, .second], from: timeTemplate)
        var merged = DateComponents()
        merged.year = day.year
        merged.month = day.month
        merged.day = day.day
        merged.hour = timeOfDay.hour
        merged.minute = timeOfDay.minute
        merged.second = 0
        merged.timeZone = timeZone
        return calendar.date(from: merged) ?? date
    }

    private func nearestDateForWeekday(_ weekday: Weekday, around date: Date, calendar: Calendar) -> Date {
        for offset in 0..<7 {
            guard let candidate = calendar.date(byAdding: .day, value: offset, to: date) else { continue }
            if Weekday.from(date: candidate, calendar: calendar) == weekday {
                return candidate
            }
        }
        return date
    }
}
