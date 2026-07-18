import SwiftUI

struct ParticipantStatusStyle {
    let label: LocalizedStringKey
    let iconName: String
    let textColor: Color
    let backgroundColor: Color

    static func forStatus(_ status: ParticipantDisplayStatus) -> ParticipantStatusStyle {
        switch status {
        case .attending:
            ParticipantStatusStyle(
                label: status.localizedLabel,
                iconName: "checkmark.circle.fill",
                textColor: Color(red: 0.02, green: 0.47, blue: 0.34),
                backgroundColor: Color(red: 0.06, green: 0.73, blue: 0.51).opacity(0.15)
            )
        case .late:
            ParticipantStatusStyle(
                label: status.localizedLabel,
                iconName: "clock.fill",
                textColor: Color(red: 0.75, green: 0.45, blue: 0.02),
                backgroundColor: Color(red: 0.96, green: 0.62, blue: 0.04).opacity(0.15)
            )
        case .notAttending:
            ParticipantStatusStyle(
                label: status.localizedLabel,
                iconName: "xmark.circle.fill",
                textColor: Color(red: 0.75, green: 0.15, blue: 0.15),
                backgroundColor: Color(red: 0.97, green: 0.44, blue: 0.44).opacity(0.15)
            )
        case .noResponse:
            ParticipantStatusStyle(
                label: status.localizedLabel,
                iconName: "questionmark.circle.fill",
                textColor: .secondary,
                backgroundColor: Color(.secondarySystemBackground)
            )
        }
    }
}
