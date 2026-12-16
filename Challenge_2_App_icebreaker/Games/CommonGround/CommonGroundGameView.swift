import SwiftUI

struct CommonGroundGameView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var players = 2
    @State private var category = 0
    @State private var step: Int?
    @State private var needsHandoff = false
    @State private var draft = ""
    @State private var answers: [String] = []
    @State private var code: [String] = []
    @State private var missed = false

    private let stops = ["Gate", "Detour", "Bridge", "Exit"]
    private let symbols = ["Moon", "Bolt", "Star"]
    private let marks = ["Moon": "☾", "Bolt": "ϟ", "Star": "★"]
    private let categories = ["Interests & Hobbies", "Life Experiences", "Values & Goals"]
    private let openingClues = [
        "Find something everyone enjoys doing on a free afternoon.",
        "Find a place, tradition, or first experience everyone has in common.",
        "Find something everyone wants to learn or get better at."
    ]

    var body: some View {
        LocalGameLayout(title: title, tint: Color(red: 0.09, green: 0.36, blue: 0.24), canvas: Color(red: 0.87, green: 0.97, blue: 0.87)) {
            if let step {
                trail
                if needsHandoff {
                    Text("Moon collected · 1 of 3 symbols").font(.headline)
                    Text("Player 2, open the Detour and read the next clue aloud.")
                } else if step < 3 {
                    if step == 2 { Text("Bolt collected · 2 of 3 symbols").font(.headline) }
                    Text("Clue \(step + 1) of 3").font(.headline)
                    Text(clue(at: step)).font(.title2.weight(.semibold))
                    TextField("Agree aloud, then enter one answer", text: $draft, axis: .vertical)
                        .lineLimit(2...4)
                        .textFieldStyle(.roundedBorder)
                } else if step == 3 {
                    Text("Star collected · 3 of 3 symbols").font(.headline)
                    Text("Tap the Gate symbol first, then the Detour symbol, then the Bridge symbol.")
                    Text(code.isEmpty ? "Choose your first symbol" : code.joined(separator: " → "))
                        .font(.headline)
                    HStack {
                        ForEach(["Star", "Moon", "Bolt"], id: \.self) { symbol in
                            Button(symbol) { code.append(symbol); missed = false }
                                .buttonStyle(.bordered)
                                .frame(minHeight: 44)
                                .disabled(code.contains(symbol))
                        }
                    }
                    if missed { Text("Try following the trail from Gate to Bridge.").foregroundStyle(.red) }
                    if !code.isEmpty { Button("Clear Code") { code = []; missed = false } }
                } else {
                    ForEach(answers.indices, id: \.self) { index in
                        LabeledContent(stops[index], value: answers[index])
                    }
                }
            } else {
                Text("Solve three clues together. Each answer earns a symbol for the exit code.")
                Picker("Players", selection: $players) {
                    ForEach(Player.supportedCounts, id: \.self) { Text("\($0)").tag($0) }
                }
                Picker("Category", selection: $category) {
                    ForEach(categories.indices, id: \.self) { Text(categories[$0]).tag($0) }
                }
            }
        } footer: {
            if let step {
                if needsHandoff {
                    Button("Open the Detour") { needsHandoff = false }
                } else if step < 3 {
                    Button(["Unlock the Gate", "Clear the Detour", "Cross the Bridge"][step]) { saveClue(at: step) }
                        .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                } else if step == 3 {
                    Button("Unlock the Exit") {
                        if code == symbols {
                            self.step = 4
                        } else {
                            missed = true
                            code = []
                        }
                    }
                    .disabled(code.count != symbols.count)
                } else {
                    Button("Play Again") { reset() }
                    Button("Back to Games") { dismiss() }
                }
            } else {
                Button("Start the Trail") { step = 0 }
            }
        }
    }

    private var title: String {
        if needsHandoff { return "Pass to Player 2" }
        guard let step else { return "Common Ground" }
        return ["Unlock the Gate", "Take the Detour", "Cross the Bridge", "Crack the Exit Code", "You Escaped!"][step]
    }

    private var trail: some View {
        HStack(alignment: .top, spacing: 4) {
            ForEach(stops.indices, id: \.self) { index in
                let earned = index < answers.count || index == stops.count - 1 && step == 4
                VStack(spacing: 4) {
                    Text(earned ? (index < symbols.count ? marks[symbols[index], default: ""] : "✓") : "\(index + 1)")
                        .font(.title2.bold())
                        .accessibilityHidden(true)
                    Text(stops[index]).font(.caption.bold())
                    if earned && index < symbols.count { Text(symbols[index]).font(.caption) }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(.white.opacity(0.75), in: .rect(cornerRadius: 12))
            }
        }
    }

    private func clue(at step: Int) -> String {
        switch step {
        case 0: openingClues[category]
        case 1: "Player 2, read aloud: Find a surprising thing all \(players) of you share. Movies, music, and video games are off-limits."
        default: "Agree on one activity everyone would actually try together."
        }
    }

    private func saveClue(at step: Int) {
        let answer = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !answer.isEmpty else { return }
        answers.append(answer)
        draft = ""
        needsHandoff = step == 0
        self.step = step + 1
    }

    private func reset() {
        step = nil
        needsHandoff = false
        draft = ""
        answers = []
        code = []
        missed = false
    }
}
