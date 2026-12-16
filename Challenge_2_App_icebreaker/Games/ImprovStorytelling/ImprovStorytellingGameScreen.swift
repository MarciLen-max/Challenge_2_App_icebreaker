import SwiftUI

struct ImprovStorytellingGameScreen: View {
    @Environment(\.dismiss) private var dismiss
    @ScaledMetric(relativeTo: .title2) private var promptHeight = 240

    let currentTurn: Int
    let totalTurns: Int
    let storySoFar: String
    var prompt: String? = nil

    @Binding var storyLine: String
    let onSubmit: () -> Void
    let onSkip: () -> Void
    var challengeWord: String? = nil
    var onWord: (() -> Void)? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                backButton

                Text("PLAYER \(currentTurn)")
                    .font(.headline)
                    .foregroundStyle(ImprovPalette.gold)
                    .frame(minWidth: 183, minHeight: 34)
                    .background(ImprovPalette.ink, in: Capsule())
                    .accessibilityLabel("Player \(currentTurn) of \(totalTurns)")
                    .padding(.top, 16)

                VStack(spacing: 12) {
                    if let prompt {
                        Text(prompt)
                            .font(.title2.weight(.semibold))
                            .multilineTextAlignment(.center)
                            .accessibilityAddTraits(.isHeader)
                    }

                    if !storySoFar.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Story so far").font(.headline)
                            Text(storySoFar)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: promptHeight)
                .padding(.vertical, 26)

                responseField

                if let onWord {
                    HStack {
                        Button("Need a word?", action: onWord)
                            .buttonStyle(.bordered)
                        if let challengeWord {
                            Text(challengeWord).font(.headline)
                        }
                    }
                    .padding(.top, 12)
                }

                action(currentTurn == totalTurns ? "FINISH STORY" : "NEXT PLAYER", primary: true, perform: onSubmit)
                    .disabled(storyLine.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .padding(.top, 30)

                action("SKIP", primary: false, perform: onSkip)
                    .padding(.top, 30)
            }
            .padding(.horizontal, 26)
            .padding(.top, 16)
            .padding(.bottom, 28)
        }
        .foregroundStyle(ImprovPalette.ink)
        .fontDesign(.rounded)
        .tint(ImprovPalette.ink)
        .scrollDismissesKeyboard(.interactively)
        .toolbar(.hidden, for: .navigationBar)
        .background { ImprovPalette.background.ignoresSafeArea() }
    }

    private var backButton: some View {
        Button {
            dismiss()
        } label: {
            Label("Back", systemImage: "chevron.left")
                .font(.subheadline.weight(.medium))
                .labelStyle(.titleAndIcon)
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .background(.regularMaterial, in: Capsule())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var responseField: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("8–10 WORDS")
                .font(.subheadline.weight(.medium))
                .accessibilityHidden(true)

            TextField("Write your line", text: $storyLine, axis: .vertical)
                .accessibilityHint("Aim for 8 to 10 words.")
                .lineLimit(1...4)
                .frame(minHeight: 44, alignment: .topLeading)

            Divider()
        }
        .padding(.horizontal, 18)
    }

    private func action(_ title: String, primary: Bool, perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            Text(title)
                .font(.title2.weight(.semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(primary ? ImprovPalette.gold : ImprovPalette.ink)
                .frame(maxWidth: .infinity, minHeight: 68)
                .background(primary ? ImprovPalette.ink : ImprovPalette.gold, in: .rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .shadow(color: primary ? .clear : .black.opacity(0.16), radius: 3, y: 3)
    }
}

#Preview {
    @Previewable @State var storyLine = ""

    NavigationStack {
        ImprovStorytellingGameScreen(
            currentTurn: 1,
            totalTurns: 4,
            storySoFar: "",
            prompt: "ONCE UPON A TIME THERE WAS…",
            storyLine: $storyLine,
            onSubmit: {},
            onSkip: {}
        )
    }
}
