import SwiftUI

struct ParticipantListView: View {
    let event: MealEvent
    let calendarMembers: [CalendarMember]

    private var selfEmail: String? {
        AppSettings.shared.userEmail?.lowercased()
    }

    private var participants: [ParticipantRow] {
        ParticipantListBuilder.rows(
            calendarMembers: calendarMembers,
            event: event,
            selfEmail: selfEmail
        )
    }

    private var attendingCount: Int {
        participants.filter { $0.status == .attending }.count
    }

    private var lateCount: Int {
        participants.filter { $0.status == .late }.count
    }

    private var notAttendingCount: Int {
        participants.filter { $0.status == .notAttending }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header

            if participants.isEmpty {
                emptyState
            } else {
                VStack(spacing: 8) {
                    ForEach(participants) { participant in
                        ParticipantRowView(participant: participant)
                    }
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        }
    }

    private var header: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "person.2")
                    .font(.body)
                    .foregroundStyle(.secondary)
                Text("Participants")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.primary)
            }

            Spacer()

            HStack(spacing: 12) {
                statusCountDot(color: .emerald, count: attendingCount)
                statusCountDot(color: .amber, count: lateCount)
                statusCountDot(color: .red, count: notAttendingCount)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    private func statusCountDot(color: StatusColor, count: Int) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color.solid)
                .frame(width: 8, height: 8)
            Text("\(count)")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "person.2")
                .font(.title)
                .foregroundStyle(.secondary.opacity(0.4))
            Text("No participants yet")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

// MARK: - Status styling

private enum StatusColor {
    case emerald
    case amber
    case red

    var solid: Color {
        switch self {
        case .emerald:
            Color(red: 0.06, green: 0.73, blue: 0.51)
        case .amber:
            Color(red: 0.96, green: 0.62, blue: 0.04)
        case .red:
            Color(red: 0.97, green: 0.44, blue: 0.44)
        }
    }
}

#Preview {
    ParticipantListPreview()
}

private struct ParticipantListPreview: View {
    init() {
        AppSettings.shared.userEmail = PreviewFixtures.selfEmail
    }

    var body: some View {
        ParticipantListView(
            event: PreviewFixtures.upcomingDinner,
            calendarMembers: PreviewFixtures.calendarMembers
        )
        .padding()
        .mealTimeContentBackground()
    }
}
