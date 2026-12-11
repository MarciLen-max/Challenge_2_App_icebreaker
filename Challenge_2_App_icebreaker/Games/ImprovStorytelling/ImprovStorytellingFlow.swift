import SwiftUI

struct ImprovStorytellingFlow: View {
    @Environment(\.dismiss) private var dismiss
    @State private var setup: ImprovStorySetup?
    @State private var turn = 1
    @State private var lines: [String] = []
    @State private var draft = ""
    @State private var title = ""
    @State private var word: String?

    var body: some View {
        if let setup {
            if turn <= setup.playerCount {
                ImprovStorytellingGameScreen(
                    currentTurn: turn,
                    totalTurns: setup.playerCount,
                    storySoFar: lines.joined(separator: " "),
                    prompt: prompt(for: setup),
                    storyLine: $draft,
                    onSubmit: { advance(saving: true) },
                    onSkip: { advance(saving: false) },
                    challengeWord: word,
                    onWord: setup.usesChallengeWord ? { suggestWord(for: setup.style) } : nil
                )
            } else {
                LocalGameLayout(title: "Your Group Story", tint: ImprovPalette.ink, canvas: ImprovPalette.cream) {
                    if lines.isEmpty {
                        Text("Everyone skipped this story.")
                    } else {
                        TextField("Give your story a title", text: $title)
                            .textFieldStyle(.roundedBorder)
                        Text(lines.joined(separator: " "))
                            .font(.title3)
                    }
                } footer: {
                    Button("Play Again") { reset(); self.setup = nil }
                    Button("Back to Games") { dismiss() }
                }
            }
        } else {
            ImprovStorytellingSheet { settings in
                reset()
                setup = settings
            }
        }
    }

    private func advance(saving: Bool) {
        let line = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        if saving && !line.isEmpty { lines.append(line) }
        draft = ""
        word = nil
        turn += 1
    }

    private func reset() {
        turn = 1
        lines = []
        draft = ""
        title = ""
        word = nil
    }

    private func prompt(for setup: ImprovStorySetup) -> String? {
        if turn == 1 { return "Who is there, and what gets the story moving?" }
        if turn == setup.playerCount { return "Bring back an earlier detail and give the story an ending." }
        return nil
    }

    private func suggestWord(for style: ImprovStoryStyle) {
        let words: [String]
        switch style {
        case .inspiration: words = ["Courage", "Promise", "Spark", "Sunrise"]
        case .fun: words = ["Goose", "Pickle", "Squeak", "Confetti"]
        case .mystery: words = ["Footprints", "Lantern", "Tunnel", "Compass"]
        }
        word = words.filter { $0 != word }.randomElement()
    }
}
