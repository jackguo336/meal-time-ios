import Foundation

enum ParticipantDisplayStatus {
    case attending
    case notAttending
    case late
    case noResponse

    var localizedLabel: String {
        switch self {
        case .attending:
            String(localized: "Attending", comment: "RSVP status")
        case .notAttending:
            String(localized: "Not Attending", comment: "RSVP status")
        case .late:
            String(localized: "Late", comment: "RSVP status")
        case .noResponse:
            String(localized: "No Response", comment: "RSVP status")
        }
    }
}

extension Participant {
    var displayStatus: ParticipantDisplayStatus {
        if isLate { return .late }
        switch googleStatus {
        case .accepted:
            return .attending
        case .declined:
            return .notAttending
        case .tentative, .needsAction:
            return .noResponse
        }
    }
}
