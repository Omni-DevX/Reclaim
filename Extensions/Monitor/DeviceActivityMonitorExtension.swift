import DeviceActivity
import Foundation

/// iOS launches this extension in the background at the start and end of the
/// block's schedule — this is what unlocks your apps on time even when
/// Reclaim isn't open.
final class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        guard activity == .reclaimBlock else { return }
        BlockEngine.reconcile()
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        guard activity == .reclaimBlock else { return }
        BlockEngine.handleIntervalEnded()
    }
}
