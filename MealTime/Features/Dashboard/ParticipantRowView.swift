import SwiftUI

struct ParticipantRowView: View {
    let participant: ParticipantRow

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        Group {
            if horizontalSizeClass == .compact {
                stackedLayout
            } else {
                horizontalLayout
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.1), lineWidth: 1)
        }
    }

    private var stackedLayout: some View {
        HStack(alignment: .top, spacing: 12) {
            avatar

            VStack(alignment: .leading, spacing: 6) {
                identityText
                statusBadge
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var horizontalLayout: some View {
        HStack(spacing: 12) {
            avatar
            identityText
            Spacer(minLength: 8)
            statusBadge
        }
    }

    private var identityText: some View {
        Group {
            if let name = participant.displayName {
                (
                    Text(name)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.primary)
                    + Text(" · ")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                    + Text(participant.email)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                )
            } else {
                Text(participant.email)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
            }
        }
        .lineLimit(1)
    }

    private var avatar: some View {
        Text(initials(for: participant))
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
            .frame(width: 40, height: 40)
            .background(Color(.secondarySystemBackground))
            .clipShape(Circle())
    }

    private var statusBadge: some View {
        let config = ParticipantStatusStyle.forStatus(participant.status)

        return HStack(spacing: 6) {
            Image(systemName: config.iconName)
                .font(.caption2.weight(.semibold))
            Text(config.label)
                .font(.caption.weight(.medium))
                .lineLimit(1)
        }
        .foregroundStyle(config.textColor)
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background(config.backgroundColor)
        .clipShape(Capsule())
        .fixedSize(horizontal: true, vertical: false)
    }

    private func initials(for participant: ParticipantRow) -> String {
        let source = participant.displayName ?? participant.email
        let parts = source.split(separator: " ").filter { !$0.isEmpty }

        if parts.count >= 2 {
            let first = parts[0].prefix(1)
            let second = parts[1].prefix(1)
            return "\(first)\(second)".uppercased()
        }

        let compact = source.split(separator: "@").first.map(String.init) ?? source
        return String(compact.prefix(2)).uppercased()
    }
}

#Preview("Compact") {
    VStack(spacing: 8) {
        ParticipantRowView(
            participant: ParticipantRow(
                email: "you@example.com",
                displayName: "You",
                status: .attending
            )
        )
        ParticipantRowView(
            participant: ParticipantRow(
                email: "jackguo336@gmail.com",
                displayName: nil,
                status: .noResponse
            )
        )
    }
    .padding()
    .mealTimeContentBackground()
    .environment(\.horizontalSizeClass, .compact)
}

#Preview("Regular") {
    ParticipantRowView(
        participant: ParticipantRow(
            email: "alex@example.com",
            displayName: "Alex",
            status: .attending
        )
    )
    .padding()
    .mealTimeContentBackground()
    .environment(\.horizontalSizeClass, .regular)
}
