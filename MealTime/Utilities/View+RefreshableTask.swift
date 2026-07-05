import SwiftUI

extension View {
    /// Runs refresh work in a `.task(id:)` so state updates during loading don't cancel the request.
    func refreshableTask(_ action: @escaping () async -> Void) -> some View {
        modifier(RefreshableTaskModifier(action: action))
    }
}

private struct RefreshableTaskModifier: ViewModifier {
    @State private var refreshId: RefreshTrigger?

    let action: () async -> Void

    func body(content: Content) -> some View {
        content
            .refreshable {
                await withCheckedContinuation { continuation in
                    refreshId = RefreshTrigger(continuation: continuation)
                }
            }
            .task(id: refreshId) {
                guard refreshId != nil else { return }
                await action()
                refreshId?.continuation.resume()
                refreshId = nil
            }
    }
}

private struct RefreshTrigger: Hashable {
    let id = UUID()
    let continuation: CheckedContinuation<Void, Never>

    static func == (lhs: RefreshTrigger, rhs: RefreshTrigger) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
