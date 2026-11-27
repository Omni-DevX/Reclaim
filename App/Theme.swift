import SwiftUI

enum Theme {
    static let accent = Color(red: 0.42, green: 0.36, blue: 0.95)
    static let accent2 = Color(red: 0.93, green: 0.36, blue: 0.62)
    static let danger = Color(red: 0.98, green: 0.42, blue: 0.38)
    static let card = Color.white.opacity(0.07)
    static let background = LinearGradient(
        colors: [Color(red: 0.05, green: 0.06, blue: 0.12), Color(red: 0.11, green: 0.08, blue: 0.22)],
        startPoint: .top, endPoint: .bottom)
    static let accentGradient = LinearGradient(colors: [accent, accent2],
                                               startPoint: .topLeading, endPoint: .bottomTrailing)
}

struct Card<Content: View>: View {
    let title: String?
    let content: Content

    init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let title {
                Text(title.uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var enabled = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(enabled ? AnyShapeStyle(Theme.accentGradient) : AnyShapeStyle(Color.gray.opacity(0.3)),
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}
