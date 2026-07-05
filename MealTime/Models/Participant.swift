import Foundation

enum GoogleResponseStatus: String, Codable {
    case accepted
    case declined
    case tentative
    case needsAction
}

struct Participant: Identifiable, Equatable {
    let email: String
    let displayName: String?
    let googleStatus: GoogleResponseStatus
    let isLate: Bool

    var id: String { email }
}
