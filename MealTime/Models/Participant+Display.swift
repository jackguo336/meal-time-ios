import SwiftUI

enum ParticipantDisplayStatus {
    case attending
    case notAttending
    case late
    case noResponse

    var localizedLabel: LocalizedStringKey {
        switch self {
        case .attending:
            "Attending"
        case .notAttending:
            "Not Attending"
        case .late:
            "Late"
        case .noResponse:
            "No Response"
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
