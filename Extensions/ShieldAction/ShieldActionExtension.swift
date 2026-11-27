import ManagedSettings
import Foundation

/// Handles button taps on the shield.
/// - Primary ("I'll stay focused") closes the blocked app.
/// - Secondary ("Open anyway" / "Motivate me again") never unlocks. It records an
///   attempt (adding penalty time in Punish mode) and redraws the shield.
final class ShieldActionExtension: ShieldActionDelegate {
    override func handle(action: ShieldAction,
                         for application: ApplicationToken,
                         completionHandler: @escaping (ShieldActionResponse) -> Void) {
        completionHandler(respond(to: action))
    }

    override func handle(action: ShieldAction,
                         for webDomain: WebDomainToken,
                         completionHandler: @escaping (ShieldActionResponse) -> Void) {
        completionHandler(respond(to: action))
    }

    override func handle(action: ShieldAction,
                         for category: ActivityCategoryToken,
                         completionHandler: @escaping (ShieldActionResponse) -> Void) {
        completionHandler(respond(to: action))
    }

    private func respond(to action: ShieldAction) -> ShieldActionResponse {
        switch action {
        case .primaryButtonPressed:
            return .close
        case .secondaryButtonPressed:
            BlockEngine.recordAttempt()
            return .defer // keep the shield up and redraw it with the new time/quote
        @unknown default:
            return .close
        }
    }
}
