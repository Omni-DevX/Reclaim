import SwiftUI
import FamilyControls
import UserNotifications

@MainActor
final class AppModel: ObservableObject {
    @Published var authorizationStatus: AuthorizationStatus = AuthorizationCenter.shared.authorizationStatus
    @Published var session: BlockSession? = SharedStore.shared.session
    @Published var lastCompleted: BlockSession? = SharedStore.shared.lastCompleted
    @Published var showCompletion = false
    @Published var now = Date()
    @Published var errorMessage: String?

    @Published var selection: FamilyActivitySelection = SharedStore.shared.selection {
        didSet { SharedStore.shared.selection = selection }
    }
    @Published var durationMinutes: Int = SharedStore.shared.durationMinutes {
        didSet { SharedStore.shared.durationMinutes = durationMinutes }
    }
    @Published var mode: BlockMode = SharedStore.shared.mode {
        didSet { SharedStore.shared.mode = mode }
    }
    @Published var penaltyMinutes: Int = SharedStore.shared.penaltyMinutes {
        didSet { SharedStore.shared.penaltyMinutes = penaltyMinutes }
    }

    var hasSelection: Bool {
        !selection.applicationTokens.isEmpty || !selection.categoryTokens.isEmpty || !selection.webDomainTokens.isEmpty
    }

    var activeSession: BlockSession? {
        guard let session, session.isActive(at: now) else { return nil }
        return session
    }

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        } catch {
            errorMessage = "Screen Time access is required to block apps. (\(error.localizedDescription))"
        }
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
    }

    /// Re-reads shared state (extensions may have changed it) and ends expired blocks.
    func refresh() {
        now = Date()
        BlockEngine.reconcile()
        let shared = SharedStore.shared
        session = shared.session
        lastCompleted = shared.lastCompleted
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
        if shared.completionUnseen {
            shared.completionUnseen = false
            showCompletion = true
        }
    }

    /// Cheap per-second tick: just re-read the session so penalties show up live.
    func tick() {
        now = Date()
        let stored = SharedStore.shared.session
        if stored != session { session = stored }
        if let session, !session.isActive(at: now) { refresh() }
    }

    func startBlock() {
        do {
            try BlockEngine.start(selection: selection,
                                  durationMinutes: durationMinutes,
                                  mode: mode,
                                  penaltyMinutes: penaltyMinutes)
        } catch {
            // Shields are already applied; only the automatic-unlock schedule failed.
            // The block still ends the next time Reclaim is opened after the end time.
            errorMessage = "Your apps are blocked, but iOS refused the unlock schedule (\(error.localizedDescription)). Open Reclaim after the timer ends to unlock."
        }
        refresh()
    }
}
