import SwiftUI
import FamilyControls

struct SetupView: View {
    @EnvironmentObject private var model: AppModel
    @State private var showPicker = false
    @State private var showConfirm = false

    private let presets = [5, 15, 30, 60, 120, 240, 480]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                appsCard
                durationCard
                modeCard
                if let last = model.lastCompleted { lastBlockCard(last) }

                Button("Start block") { showConfirm = true }
                    .buttonStyle(PrimaryButtonStyle(enabled: model.hasSelection))
                    .disabled(!model.hasSelection)
                    .padding(.top, 4)
            }
            .padding(20)
        }
        .familyActivityPicker(isPresented: $showPicker, selection: $model.selection)
        .confirmationDialog("Lock for \(DurationFormat.minutes(model.durationMinutes))?",
                            isPresented: $showConfirm, titleVisibility: .visible) {
            Button("Lock it — no way back", role: .destructive) { model.startBlock() }
            Button("Not yet", role: .cancel) {}
        } message: {
            Text("Once the block starts there is no unlock button. Your apps open again only when the timer ends.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("New block").font(.largeTitle.bold())
            Text("Choose what to lock and for how long.").foregroundStyle(.secondary)
        }
        .padding(.bottom, 4)
    }

    private var appsCard: some View {
        Card("What to block") {
            Button { showPicker = true } label: {
                HStack {
                    Image(systemName: "square.grid.2x2.fill").foregroundStyle(Theme.accent)
                    Text(model.hasSelection ? selectionSummary : "Choose apps & categories")
                        .foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(.secondary)
                }
            }

            if !model.selection.applicationTokens.isEmpty || !model.selection.categoryTokens.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(Array(model.selection.categoryTokens), id: \.self) { token in
                            Label(token).labelStyle(.titleAndIcon).font(.caption)
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(Color.white.opacity(0.08), in: Capsule())
                        }
                        ForEach(Array(model.selection.applicationTokens), id: \.self) { token in
                            Label(token).labelStyle(.iconOnly).scaleEffect(1.4).frame(width: 40, height: 40)
                        }
                    }
                }
            }

            Text("Tip: tick the **Social** category for Facebook, Instagram, WhatsApp & co., or expand categories to pick apps like YouTube and Uber Eats individually.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var selectionSummary: String {
        var parts: [String] = []
        let apps = model.selection.applicationTokens.count
        let cats = model.selection.categoryTokens.count
        let sites = model.selection.webDomainTokens.count
        if apps > 0 { parts.append("\(apps) app\(apps == 1 ? "" : "s")") }
        if cats > 0 { parts.append("\(cats) categor\(cats == 1 ? "y" : "ies")") }
        if sites > 0 { parts.append("\(sites) site\(sites == 1 ? "" : "s")") }
        return parts.joined(separator: ", ")
    }

    private var durationCard: some View {
        Card("Duration") {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(presets, id: \.self) { minutes in
                        chip(DurationFormat.minutes(minutes), selected: model.durationMinutes == minutes) {
                            model.durationMinutes = minutes
                        }
                    }
                }
            }
            Stepper(value: $model.durationMinutes, in: 5...1440, step: 5) {
                Text(DurationFormat.minutes(model.durationMinutes)).font(.title2.bold().monospacedDigit())
            }
        }
    }

    private var modeCard: some View {
        Card("If I try to open a blocked app") {
            Picker("Mode", selection: $model.mode) {
                ForEach(BlockMode.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)

            Text(model.mode.explanation)
                .font(.footnote)
                .foregroundStyle(.secondary)

            if model.mode == .punish {
                Stepper(value: $model.penaltyMinutes, in: 1...60) {
                    HStack {
                        Image(systemName: "flame.fill").foregroundStyle(Theme.danger)
                        Text("+\(model.penaltyMinutes) min per attempt")
                    }
                }
            }
        }
    }

    private func lastBlockCard(_ s: BlockSession) -> some View {
        Card("Last block") {
            HStack {
                stat("\(DurationFormat.short(s.totalDuration))", "focused")
                Spacer()
                stat("\(s.attempts)", "attempts")
                Spacer()
                stat("+\(DurationFormat.short(s.addedPenalty))", "penalty")
            }
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.headline.monospacedDigit())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func chip(_ text: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14).padding(.vertical, 8)
                .foregroundStyle(selected ? Color.white : Color.primary)
                .background(selected ? AnyShapeStyle(Theme.accentGradient) : AnyShapeStyle(Color.white.opacity(0.08)),
                            in: Capsule())
        }
        .buttonStyle(.plain)
    }
}
