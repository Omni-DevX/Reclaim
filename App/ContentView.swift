import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var model: AppModel
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            if model.authorizationStatus != .approved {
                OnboardingView()
            } else if let session = model.activeSession {
                ActiveBlockView(session: session)
            } else {
                SetupView()
            }
        }
        .preferredColorScheme(.dark)
        .tint(Theme.accent)
        .onAppear { model.refresh() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            model.refresh()
        }
        .onReceive(timer) { _ in model.tick() }
        .alert("Block complete 🎉", isPresented: $model.showCompletion, presenting: model.lastCompleted) { _ in
            Button("Nice") {}
        } message: { s in
            Text(completionMessage(s))
        }
        .alert("Heads up", isPresented: Binding(get: { model.errorMessage != nil },
                                                set: { if !$0 { model.errorMessage = nil } })) {
            Button("OK") {}
        } message: {
            Text(model.errorMessage ?? "")
        }
    }

    private func completionMessage(_ s: BlockSession) -> String {
        var text = "You stayed off for \(DurationFormat.short(s.totalDuration))."
        if s.attempts > 0 {
            text += " You tried to open a blocked app \(s.attempts) time\(s.attempts == 1 ? "" : "s")"
            text += s.addedPenalty > 0 ? ", which added \(DurationFormat.short(s.addedPenalty))." : "."
        } else {
            text += " Zero attempts — flawless."
        }
        return text
    }
}
