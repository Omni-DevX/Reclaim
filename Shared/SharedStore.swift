import Foundation
import FamilyControls

/// Thin wrapper around the App Group `UserDefaults` that every target shares.
/// The App Group id is injected into each target's Info.plist (`AppGroupID`)
/// from the `APP_GROUP_ID` build setting in project.yml.
final class SharedStore {
    static let shared = SharedStore()

    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private enum Key {
        static let session = "session"
        static let selection = "selection"
        static let lastCompleted = "lastCompleted"
        static let completionUnseen = "completionUnseen"
        static let scheduledEnd = "scheduledEnd"
        static let durationMinutes = "pref.durationMinutes"
        static let mode = "pref.mode"
        static let penaltyMinutes = "pref.penaltyMinutes"
    }

    private init() {
        let groupID = Bundle.main.object(forInfoDictionaryKey: "AppGroupID") as? String
        if let groupID, let groupDefaults = UserDefaults(suiteName: groupID) {
            defaults = groupDefaults
        } else {
            assertionFailure("App Group not configured — check APP_GROUP_ID in project.yml")
            defaults = .standard
        }
    }

    // MARK: Block state

    var session: BlockSession? {
        get { decode(BlockSession.self, Key.session) }
        set { encode(newValue, Key.session) }
    }

    var selection: FamilyActivitySelection {
        get { decode(FamilyActivitySelection.self, Key.selection) ?? FamilyActivitySelection() }
        set { encode(newValue, Key.selection) }
    }

    var lastCompleted: BlockSession? {
        get { decode(BlockSession.self, Key.lastCompleted) }
        set { encode(newValue, Key.lastCompleted) }
    }

    var completionUnseen: Bool {
        get { defaults.bool(forKey: Key.completionUnseen) }
        set { defaults.set(newValue, forKey: Key.completionUnseen) }
    }

    /// End date of the DeviceActivity schedule that is currently registered.
    var scheduledEnd: Date? {
        get { defaults.object(forKey: Key.scheduledEnd) as? Date }
        set { defaults.set(newValue, forKey: Key.scheduledEnd) }
    }

    // MARK: Preferences (remembered between blocks)

    var durationMinutes: Int {
        get { let v = defaults.integer(forKey: Key.durationMinutes); return v > 0 ? v : 60 }
        set { defaults.set(newValue, forKey: Key.durationMinutes) }
    }

    var mode: BlockMode {
        get { BlockMode(rawValue: defaults.string(forKey: Key.mode) ?? "") ?? .punish }
        set { defaults.set(newValue.rawValue, forKey: Key.mode) }
    }

    var penaltyMinutes: Int {
        get { let v = defaults.integer(forKey: Key.penaltyMinutes); return v > 0 ? v : 10 }
        set { defaults.set(newValue, forKey: Key.penaltyMinutes) }
    }

    // MARK: Helpers

    private func decode<T: Decodable>(_ type: T.Type, _ key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    private func encode<T: Encodable>(_ value: T?, _ key: String) {
        guard let value, let data = try? encoder.encode(value) else {
            defaults.removeObject(forKey: key)
            return
        }
        defaults.set(data, forKey: key)
    }
}
