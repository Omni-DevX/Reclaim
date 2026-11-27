import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Builds the screen you see instead of Instagram/YouTube/etc. while a block is active.
final class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        makeConfiguration(for: application.localizedDisplayName)
    }

    override func configuration(shielding application: Application,
                                in category: ActivityCategory) -> ShieldConfiguration {
        makeConfiguration(for: application.localizedDisplayName)
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        makeConfiguration(for: webDomain.domain)
    }

    override func configuration(shielding webDomain: WebDomain,
                                in category: ActivityCategory) -> ShieldConfiguration {
        makeConfiguration(for: webDomain.domain)
    }

    private func makeConfiguration(for name: String?) -> ShieldConfiguration {
        let session = SharedStore.shared.session
        let appName = name ?? "This app"
        let quote = Quotes.quote(at: session?.quoteIndex ?? 0)
        let remaining = DurationFormat.short(session?.remaining() ?? 0)

        let title: String
        var details: [String] = []
        let secondaryText: String

        switch session?.mode ?? .motivate {
        case .motivate:
            title = "\(appName) is locked"
            secondaryText = "Motivate me again"
        case .punish:
            let penalty = session?.penaltyMinutes ?? 0
            if let attempts = session?.attempts, attempts > 0 {
                title = "Nice try. +\(DurationFormat.short(session?.addedPenalty ?? 0)) so far"
            } else {
                title = "\(appName) is locked"
            }
            details.append("Opening anyway adds \(penalty) min to your lock.")
            secondaryText = "Open anyway (+\(penalty) min)"
        }

        let subtitle = (["“\(quote)”", "Unlocks in \(remaining)"] + details).joined(separator: "\n\n")

        return ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: UIColor(red: 0.06, green: 0.07, blue: 0.13, alpha: 1),
            icon: UIImage(systemName: "hourglass"),
            title: ShieldConfiguration.Label(text: title, color: .white),
            subtitle: ShieldConfiguration.Label(text: subtitle,
                                                color: UIColor.white.withAlphaComponent(0.8)),
            primaryButtonLabel: ShieldConfiguration.Label(text: "I'll stay focused", color: .white),
            primaryButtonBackgroundColor: UIColor(red: 0.42, green: 0.36, blue: 0.95, alpha: 1),
            secondaryButtonLabel: ShieldConfiguration.Label(text: secondaryText,
                                                            color: UIColor.white.withAlphaComponent(0.7))
        )
    }
}
