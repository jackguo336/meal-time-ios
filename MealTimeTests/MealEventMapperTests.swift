import Testing
import Foundation
@testable import MealTime

struct MealEventMapperTests {
    @Test func mapsMealTypeFromExtendedProperty() throws {
        let json = """
        {
          "id": "evt1",
          "summary": "Breakfast",
          "start": { "dateTime": "2026-05-27T08:00:00-07:00", "timeZone": "America/Los_Angeles" },
          "end": { "dateTime": "2026-05-27T08:30:00-07:00", "timeZone": "America/Los_Angeles" },
          "extendedProperties": { "private": { "mealType": "breakfast", "mealTimeLate": "[]" } }
        }
        """
        let dto = try JSONDecoder().decode(CalendarEventDTO.self, from: Data(json.utf8))
        let event = MealEventMapper.map(dto: dto, calendarId: "cal")
        #expect(event?.mealType == .breakfast)
    }

    @Test func detectsModifiedException() throws {
        let json = """
        {
          "id": "inst1",
          "summary": "Breakfast",
          "recurringEventId": "master1",
          "originalStartTime": { "dateTime": "2026-05-27T08:00:00-07:00", "timeZone": "America/Los_Angeles" },
          "start": { "dateTime": "2026-05-27T07:00:00-07:00", "timeZone": "America/Los_Angeles" },
          "end": { "dateTime": "2026-05-27T07:30:00-07:00", "timeZone": "America/Los_Angeles" },
          "extendedProperties": { "private": { "mealType": "breakfast" } }
        }
        """
        let dto = try JSONDecoder().decode(CalendarEventDTO.self, from: Data(json.utf8))
        let event = MealEventMapper.map(dto: dto, calendarId: "cal")
        #expect(event?.isModifiedException == true)
    }
}
