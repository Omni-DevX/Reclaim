import Foundation

enum Quotes {
    static let all: [String] = [
        "The feed will still be there later. This moment won't.",
        "You blocked this for a reason. Trust the version of you who did.",
        "Boredom is where your best ideas are hiding.",
        "Every time you don't open it, the habit gets weaker.",
        "Scrolling is easy. Becoming who you want to be is better.",
        "Nothing on there is more important than what you're doing right now.",
        "You're not missing out. You're opting in — to your own life.",
        "Put the phone down. Take one deep breath. Do the next small thing.",
        "Discipline is choosing what you want most over what you want now.",
        "Your attention is the most valuable thing you own. Spend it on purpose.",
        "Five minutes of focus beats an hour of half-attention.",
        "Cravings pass in about ten minutes. Outlast this one.",
        "Drink some water. Stretch. Then get back to it.",
        "Future you is going to be really proud of this moment.",
        "The urge is just a notification from an old habit. Dismiss it.",
        "Hungry? Cook something. You'll save money and feel better.",
        "Call a friend instead of watching strangers.",
        "Small wins, every day. This is one of them.",
    ]

    static func quote(at index: Int) -> String {
        all[((index % all.count) + all.count) % all.count]
    }
}

enum DurationFormat {
    /// "1:05:09" or "04:59"
    static func countdown(_ interval: TimeInterval) -> String {
        let total = Int(interval.rounded(.up))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }

    /// "2h 15m", "45m", "<1m"
    static func short(_ interval: TimeInterval) -> String {
        if interval <= 0 { return "0m" }
        if interval < 60 { return "<1m" }
        let minutes = Int((interval / 60).rounded(.up))
        let h = minutes / 60, m = minutes % 60
        if h == 0 { return "\(m)m" }
        return m == 0 ? "\(h)h" : "\(h)h \(m)m"
    }

    static func minutes(_ minutes: Int) -> String { short(TimeInterval(minutes * 60)) }
}
