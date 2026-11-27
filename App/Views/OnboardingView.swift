import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var model: AppModel
    @State private var isRequesting = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            Image(systemName: "hourglass")
                .font(.system(size: 72, weight: .semibold))
                .foregroundStyle(Theme.accentGradient)

            VStack(spacing: 10) {
                Text("Reclaim")
                    .font(.largeTitle.bold())
                Text("Lock distracting apps for a set time.\nNo early unlocks. No excuses.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 14) {
                feature("lock.fill", "Block Instagram, YouTube, WhatsApp, Uber Eats — anything.")
                feature("timer", "Once started, a block can't be stopped until the timer ends.")
                feature("flame.fill", "Try to cheat and get motivated — or punished with extra time.")
            }
            .padding(.horizontal, 8)

            Spacer()

            Button {
                isRequesting = true
                Task {
                    await model.requestAuthorization()
                    isRequesting = false
                }
            } label: {
                if isRequesting { ProgressView().tint(.white) } else { Text("Allow Screen Time access") }
            }
            .buttonStyle(PrimaryButtonStyle())

            Text("Reclaim uses Apple's Screen Time API. Your app list never leaves your phone.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
    }

    private func feature(_ icon: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundStyle(Theme.accent)
            Text(text)
        }
    }
}
