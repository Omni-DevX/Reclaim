import Foundation

/// What happens when you try to open a blocked app and tap "Open anyway".
enum BlockMode: String, Codable, CaseIterable, Identifiable {
    /// Show a fresh motivational message. No extra time.
    case motivate
    /// Every attempt adds penalty minutes to the block.
    case punish

    var id: String { rawValue }

    var title: String {
        switch self {
        case .motivate: return "Motivate me"
        case .punish: return "Punish me"
        }
    }

    var explanation: String {
        switch self {
        case .motivate:
            return "When you try to open a blocked app you'll get a push of motivation instead."
        case .punish:
            return "Every time you tap \"Open anyway\" on a blocked app, extra time is added to the lock."
        }
    }
}

/// A single running block. Stored in the shared App Group so the app and all
/// three extensions see the same state.
struct BlockSession: Codable, Equatable {
    var startDate: Date
    /// When the apps unlock. Grows when penalties are applied.
    var endDate: Date
    /// The end date the user originally picked (used to show penalty time).
    var originalEndDate: Date
    var mode: BlockMode
    var penaltyMinutes: Int
    /// Number of times the user tapped "Open anyway" on a shield.
    var attempts: Int = 0
    /// Which motivational quote the shield shows; rotates on every attempt.
    var quoteIndex: Int = 0

    func isActive(at now: Date = Date()) -> Bool { now < endDate }
    func remaining(at now: Date = Date()) -> TimeInterval { max(0, endDate.timeIntervalSince(now)) }
    var totalDuration: TimeInterval { endDate.timeIntervalSince(startDate) }
    var addedPenalty: TimeInterval { max(0, endDate.timeIntervalSince(originalEndDate)) }

    func progress(at now: Date = Date()) -> Double {
        guard totalDuration > 0 else { return 1 }
        return min(1, max(0, now.timeIntervalSince(startDate) / totalDuration))
    }
}
