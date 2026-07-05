import Foundation

struct CalendarMember: Identifiable, Equatable {
    let email: String
    let displayName: String?

    var id: String { email }
}
