import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity
import UserNotifications

extension ManagedSettingsStore.Name {
    static let reclaim = Self("reclaim")
}

extension DeviceActivityName {
    static let reclaimBlock = Self("reclaim.block")
}

/// All blocking logic lives here so the app and the extensions behave identically.
///
/// How a block works:
/// 1. `start` writes the session to the App Group and immediately applies
///    shields through `ManagedSettingsStore` (this is the actual "block").
/// 2. A one-off `DeviceActivitySchedule` ending at `endDate` is registered.
///    When it ends, iOS wakes `ReclaimMonitor`, which calls `handleIntervalEnded`
///    and removes the shields — even if Reclaim itself is not running.
/// 3. Penalties move `endDate` later and re-register the schedule.
/// There is deliberately no "stop early" API.
enum BlockEngine {
    static let store = ManagedSettingsStore(named: .reclaim)
    private static let notificationID = "reclaim.block.end"

    /// DeviceActivity rejects intervals shorter than 15 minutes, so short
    /// schedules start a little in the past. Only the end time matters to us.
    private static let minimumInterval: TimeInterval = 15 * 60 + 60

    // MARK: Public API

    static func start(selection: FamilyActivitySelection,
                      durationMinutes: Int,
                      mode: BlockMode,
                      penaltyMinutes: Int) throws {
        let now = Date()
        let end = now.addingTimeInterval(TimeInterval(durationMinutes * 60))
        let session = BlockSession(startDate: now,
                                   endDate: end,
                                   originalEndDate: end,
                                   mode: mode,
                                   penaltyMinutes: penaltyMinutes,
                                   quoteIndex: Int.random(in: 0..<Quotes.all.count))
        let shared = SharedStore.shared
        shared.selection = selection
        shared.session = session

        applyShields(selection)
        scheduleEndNotification(at: end)
        try scheduleMonitor(until: end)
    }

    /// Called by the shield when the user taps "Open anyway".
    /// Punish mode adds time; motivate mode just rotates the message.
    @discardableResult
    static func recordAttempt() -> BlockSession? {
        let shared = SharedStore.shared
        guard var session = shared.session, session.isActive() else { return nil }

        session.attempts += 1
        session.quoteIndex += 1
        if session.mode == .punish {
            session.endDate.addTimeInterval(TimeInterval(session.penaltyMinutes * 60))
        }
        shared.session = session

        if session.mode == .punish {
            scheduleEndNotification(at: session.endDate)
            try? scheduleMonitor(until: session.endDate)
        }
        return session
    }

    /// Makes the device match the stored state: shields on while a block is
    /// active, everything removed once it has expired. Safe to call anytime.
    static func reconcile() {
        guard let session = SharedStore.shared.session else {
            store.clearAllSettings()
            return
        }
        if session.isActive() {
            applyShields(SharedStore.shared.selection)
        } else {
            finish()
        }
    }

    /// Called by the monitor extension when a DeviceActivity interval ends.
    static func handleIntervalEnded() {
        let shared = SharedStore.shared
        guard let session = shared.session else {
            store.clearAllSettings()
            return
        }
        guard session.isActive() else {
            finish()
            return
        }
        // Still locked (a penalty pushed the end date out). Keep shields up and,
        // if the schedule that just ended was the current one, register a new one.
        applyShields(shared.selection)
        if let scheduledEnd = shared.scheduledEnd, Date() >= scheduledEnd.addingTimeInterval(-5) {
            try? scheduleMonitor(until: session.endDate)
        }
    }

    // MARK: Internals

    private static func applyShields(_ selection: FamilyActivitySelection) {
        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : selection.webDomainTokens
        if selection.categoryTokens.isEmpty {
            store.shield.applicationCategories = nil
            store.shield.webDomainCategories = nil
        } else {
            store.shield.applicationCategories = .specific(selection.categoryTokens)
            store.shield.webDomainCategories = .specific(selection.categoryTokens)
        }
        // Stops you from deleting apps (including Reclaim) to escape the block.
        store.application.denyAppRemoval = true
    }

    private static func finish() {
        let shared = SharedStore.shared
        if let session = shared.session {
            shared.lastCompleted = session
            shared.completionUnseen = true
        }
        shared.session = nil
        shared.scheduledEnd = nil
        store.clearAllSettings()
        DeviceActivityCenter().stopMonitoring([.reclaimBlock])
    }

    private static func scheduleMonitor(until end: Date) throws {
        let shared = SharedStore.shared
        let previousEnd = shared.scheduledEnd
        // Record the new end *before* stopping the old schedule so that a
        // stop-triggered `intervalDidEnd` doesn't reschedule in a loop.
        shared.scheduledEnd = end

        let center = DeviceActivityCenter()
        center.stopMonitoring([.reclaimBlock])

        let start = min(Date(), end.addingTimeInterval(-minimumInterval))
        let calendar = Calendar.current
        let components: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
        let schedule = DeviceActivitySchedule(
            intervalStart: calendar.dateComponents(components, from: start),
            intervalEnd: calendar.dateComponents(components, from: end),
            repeats: false
        )
        do {
            try center.startMonitoring(.reclaimBlock, during: schedule)
        } catch {
            shared.scheduledEnd = previousEnd
            throw error
        }
    }

    private static func scheduleEndNotification(at date: Date) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [notificationID])

        let content = UNMutableNotificationContent()
        content.title = "You did it 🎉"
        content.body = "Your Reclaim block is over. Tap to see how you did."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, date.timeIntervalSinceNow),
                                                        repeats: false)
        center.add(UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger))
    }
}
