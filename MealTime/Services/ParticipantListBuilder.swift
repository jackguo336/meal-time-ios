import Foundation

struct ParticipantRow: Identifiable {
    let email: String
    let displayName: String?
    let status: ParticipantDisplayStatus

    var id: String { email }
}

enum ParticipantListBuilder {
    static func rows(
        calendarMembers: [CalendarMember],
        event: MealEvent,
        selfEmail: String?
    ) -> [ParticipantRow] {
        let attendeeByEmail = Dictionary(
            uniqueKeysWithValues: event.attendees.map { ($0.email.lowercased(), $0) }
        )
        let members = calendarMembers.isEmpty
            ? event.attendees.map { CalendarMember(email: $0.email, displayName: $0.displayName) }
            : calendarMembers

        var rows = members.map { member in
            let attendee = attendeeByEmail[member.email.lowercased()]
            return ParticipantRow(
                email: member.email,
                displayName: attendee?.displayName ?? member.displayName,
                status: attendee?.displayStatus ?? .noResponse
            )
        }

        rows.sort { a, b in
            let aIsSelf = selfEmail != nil && a.email.lowercased() == selfEmail
            let bIsSelf = selfEmail != nil && b.email.lowercased() == selfEmail
            if aIsSelf != bIsSelf { return aIsSelf }
            return (a.displayName ?? a.email).localizedCaseInsensitiveCompare(b.displayName ?? b.email) == .orderedAscending
        }
        return rows
    }
}
