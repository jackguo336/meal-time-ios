import SwiftUI

struct SelfParticipantActionsView: View {
    let event: MealEvent
    let onRSVP: (String, GoogleResponseStatus) async -> Void
    let onLate: (String, Bool) async -> Void

    @State private var pendingAction: PendingAction?

    private enum PendingAction {
        case attending
        case notAttending
        case late
    }

    private var selfParticipant: Participant? {
        guard let email = AppSettings.shared.userEmail?.lowercased() else { return nil }
        return event.attendees.first { $0.email.lowercased() == email }
    }

    var body: some View {
        if let email = AppSettings.shared.userEmail {
            let participant = selfParticipant
            VStack(alignment: .leading, spacing: 16) {
                header

                VStack(spacing: 8) {
                    let isLate = participant?.isLate == true

                    actionRow(
                        String(localized: "Attending", comment: "RSVP action"),
                        style: .forStatus(.attending),
                        isSelected: !isLate && participant?.googleStatus == .accepted,
                        isLoading: pendingAction == .attending
                    ) {
                        pendingAction = .attending
                        defer { pendingAction = nil }
                        await onRSVP(email, .accepted)
                        if isLate {
                            await onLate(email, false)
                        }
                    }
                    actionRow(
                        String(localized: "Not attending", comment: "RSVP action"),
                        style: .forStatus(.notAttending),
                        isSelected: !isLate && participant?.googleStatus == .declined,
                        isLoading: pendingAction == .notAttending
                    ) {
                        pendingAction = .notAttending
                        defer { pendingAction = nil }
                        await onRSVP(email, .declined)
                        if isLate {
                            await onLate(email, false)
                        }
                    }
                    actionRow(
                        String(localized: "Late", comment: "RSVP action"),
                        style: .forStatus(.late),
                        isSelected: isLate,
                        isLoading: pendingAction == .late
                    ) {
                        guard !isLate else { return }
                        pendingAction = .late
                        defer { pendingAction = nil }
                        await onLate(email, true)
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
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "hand.raised")
                .font(.body)
                .foregroundStyle(.secondary)
            Text("Your response")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)
        }
    }

    private func actionRow(
        _ title: String,
        style: ParticipantStatusStyle,
        isSelected: Bool,
        isLoading: Bool,
        action: @escaping () async -> Void
    ) -> some View {
        Button {
            Task { await action() }
        } label: {
            HStack(spacing: 12) {
                Group {
                    if isLoading {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Image(systemName: style.iconName)
                    }
                }
                .font(.body.weight(.semibold))
                .foregroundStyle(isSelected ? style.textColor : .secondary)
                .frame(width: 20, height: 20)

                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)

                Spacer(minLength: 8)

                if isSelected, !isLoading {
                    Image(systemName: "checkmark")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(style.textColor)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(isSelected ? style.backgroundColor : Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.1), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .disabled(pendingAction != nil)
    }
}

#Preview("In event") {
    SelfParticipantActionsPreview(inEvent: true)
}

#Preview("Not in event") {
    SelfParticipantActionsPreview(inEvent: false)
}

private struct SelfParticipantActionsPreview: View {
    let inEvent: Bool

    init(inEvent: Bool = true) {
        self.inEvent = inEvent
        AppSettings.shared.userEmail = PreviewFixtures.selfEmail
    }

    var body: some View {
        SelfParticipantActionsView(
            event: PreviewFixtures.meal(
                startTime: Calendar.current.date(byAdding: .hour, value: 2, to: Date()) ?? Date(),
                attendees: inEvent ? PreviewFixtures.participants : PreviewFixtures.participants.filter { $0.email != PreviewFixtures.selfEmail }
            ),
            onRSVP: { _, _ in },
            onLate: { _, _ in }
        )
        .padding()
        .mealTimeContentBackground()
    }
}
