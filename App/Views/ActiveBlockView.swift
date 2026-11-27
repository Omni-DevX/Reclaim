import SwiftUI

struct ActiveBlockView: View {
    @EnvironmentObject private var model: AppModel
    let session: BlockSession

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 6) {
                    Text("Locked in").font(.largeTitle.bold())
                    Text(session.mode == .punish
                         ? "Each attempt adds \(session.penaltyMinutes) min."
                         : "Stay strong. You've got this.")
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 12)

                ring

                HStack(spacing: 12) {
                    statCard(value: "\(session.attempts)", label: "attempts", icon: "hand.raised.fill", color: Theme.accent)
                    statCard(value: "+\(DurationFormat.short(session.addedPenalty))", label: "penalty", icon: "flame.fill", color: Theme.danger)
                }

                Card {
                    Image(systemName: "quote.opening").foregroundStyle(Theme.accent)
                    Text(Quotes.quote(at: session.quoteIndex)).font(.title3.weight(.medium))
                }

                Label("There's no unlock button. That's the point.", systemImage: "lock.fill")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
        }
    }

    private var ring: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.08), lineWidth: 18)
            Circle()
                .trim(from: 0, to: session.progress(at: model.now))
                .stroke(Theme.accentGradient, style: StrokeStyle(lineWidth: 18, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: model.now)
            VStack(spacing: 6) {
                Text(DurationFormat.countdown(session.remaining(at: model.now)))
                    .font(.system(size: 52, weight: .bold, design: .rounded).monospacedDigit())
                Text("Unlocks at \(session.endDate.formatted(date: .omitted, time: .shortened))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 280, height: 280)
        .padding(.vertical, 8)
    }

    private func statCard(value: String, label: String, icon: String, color: Color) -> some View {
        Card {
            HStack {
                Image(systemName: icon).foregroundStyle(color)
                VStack(alignment: .leading, spacing: 2) {
                    Text(value).font(.title3.bold().monospacedDigit())
                    Text(label).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
}
