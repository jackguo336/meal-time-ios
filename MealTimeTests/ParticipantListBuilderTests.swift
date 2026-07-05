import Testing
import Foundation
@testable import MealTime

struct ParticipantDisplayTests {
    @Test func displayStatusForAttendee() {
        let attending = Participant(email: "a@test.com", displayName: nil, googleStatus: .accepted, isLate: false)
        let declined = Participant(email: "b@test.com", displayName: nil, googleStatus: .declined, isLate: false)
        let late = Participant(email: "c@test.com", displayName: nil, googleStatus: .accepted, isLate: true)
        let awaiting = Participant(email: "d@test.com", displayName: nil, googleStatus: .needsAction, isLate: false)

        #expect(attending.displayStatus == .attending)
        #expect(declined.displayStatus == .notAttending)
        #expect(late.displayStatus == .late)
        #expect(awaiting.displayStatus == .noResponse)
    }
}

struct ParticipantListBuilderTests {
    @Test func rowsIncludeCalendarMembersNotOnEvent() {
        let event = MealEvent(
            id: "1",
            calendarId: "cal",
            mealType: .dinner,
            startTime: Date(),
            endTime: Date(),
            isRecurringInstance: false,
            recurringEventId: nil,
            originalStartTime: nil,
            isModifiedException: false,
            attendees: [
                Participant(email: "on@test.com", displayName: "On Event", googleStatus: .accepted, isLate: false)
            ],
            lateEmails: []
        )
        let members = [
            CalendarMember(email: "on@test.com", displayName: nil),
            CalendarMember(email: "off@test.com", displayName: "Off Event")
        ]

        let rows = ParticipantListBuilder.rows(calendarMembers: members, event: event, selfEmail: nil)
        #expect(rows.count == 2)
        #expect(rows.first { $0.email == "on@test.com" }?.status == .attending)
        #expect(rows.first { $0.email == "off@test.com" }?.status == .noResponse)
    }
}
