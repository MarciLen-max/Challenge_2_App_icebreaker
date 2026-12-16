import SwiftUI

struct LinkUpGameView: View {
    private enum Phase { case setup, ready, playing, recap, finished }

    @Environment(\.dismiss) private var dismiss
    @State private var phase = Phase.setup
    @State private var players = 2
    @State private var vibe = 0
    @State private var prompts: [String] = []
    @State private var scores: [Int] = []
    @State private var answerCount = 0
    @State private var secondsLeft = 25
    @State private var deadline: ContinuousClock.Instant?

    private let vibes = ["Casual", "Professional", "Close Friends"]
    private let categories = [
        ["Snacks for a road trip", "Things to do on a rainy day", "Unusual pizza toppings", "Things to pack for the beach", "Animals that would make terrible roommates", "Things that fit in a backpack"],
        ["Tools that help a team work together", "Ways to welcome someone new", "Things to bring to a team lunch", "Skills you’d like to learn", "Places to get inspiration", "Ways to celebrate finishing a project"],
        ["Things to do on a day off", "Ridiculous group chat names", "Things to bring to movie night", "Places you’d go on a road trip", "Things worth celebrating", "Activities everyone should try once"]
    ]
    private let duration = 25

    private var rounds: Int { max(3, players) }
    private var target: Int { max(5, players) }
    private var roundNumber: Int { phase == .recap ? scores.count : scores.count + 1 }
    private var holder: Int { scores.count % players + 1 }

    var body: some View {
        LocalGameLayout(title: title, tint: Color(red: 0.10, green: 0.36, blue: 0.36), canvas: Color(red: 0.85, green: 0.97, blue: 0.94)) {
            switch phase {
            case .setup:
                Text("Call out answers and beat the clock together.")
                Picker("Players", selection: $players) {
                    ForEach(Player.supportedCounts, id: \.self) { Text("\($0)").tag($0) }
                }
                Picker("Vibe", selection: $vibe) {
                    ForEach(vibes.indices, id: \.self) { Text(vibes[$0]).tag($0) }
                }
            case .ready:
                roundLabel
                Text("Player \(holder) holds the phone and starts the clock. Take turns clockwise calling out new answers. Tap once per answer. Repeats don’t count.")
                Text("Team goal: \(target) answers in \(duration) seconds.").font(.headline)
            case .playing:
                roundLabel
                Text("\(secondsLeft)s")
                    .font(.largeTitle.monospacedDigit().bold())
                    .accessibilityLabel("\(secondsLeft) seconds remaining")
                ProgressView(value: Double(answerCount), total: Double(target))
                Text("\(answerCount) of \(target) answers").font(.headline)
                Text("Call out one new answer each. Pass if you’re stuck.")
            case .recap:
                roundLabel
                Text("Your team got \(answerCount) of \(target) answers.").font(.title2)
            case .finished:
                Text("\(scores.reduce(0, +)) total answers").font(.title)
                Text("\(scores.filter { $0 >= target }.count) of \(rounds) round targets hit.")
            }
        } footer: {
            switch phase {
            case .setup:
                Button("Play Game") {
                    scores = []
                    prompts = Array(categories[vibe].shuffled().prefix(rounds))
                    phase = .ready
                }
            case .ready:
                Button("Start the Clock") {
                    answerCount = 0
                    secondsLeft = duration
                    deadline = .now.advanced(by: .seconds(duration))
                    phase = .playing
                }
            case .playing:
                Button("+1 Answer") { recordAnswer() }
            case .recap:
                Button(scores.count == rounds ? "See Team Score" : "Next Round") {
                    phase = scores.count == rounds ? .finished : .ready
                }
            case .finished:
                Button("Play Again") { phase = .setup }
                Button("Back to Games") { dismiss() }
            }
        }
        .task(id: deadline) {
            guard let deadline else { return }
            while !Task.isCancelled, phase == .playing {
                let remaining = ContinuousClock.now.duration(to: deadline)
                if remaining <= .zero {
                    finishRound()
                    return
                }
                let components = remaining.components
                secondsLeft = Int(components.seconds) + (components.attoseconds > 0 ? 1 : 0)
                do { try await Task.sleep(for: .milliseconds(100)) }
                catch { return }
            }
        }
    }

    private var title: String {
        switch phase {
        case .setup: "Link’d Up"
        case .ready: scores.isEmpty ? "Ready to Race?" : "Pass to Player \(holder)"
        case .playing: prompts[scores.count]
        case .recap: answerCount >= target ? "Target Hit!" : "Time’s Up!"
        case .finished: "Team Score"
        }
    }

    private var roundLabel: some View {
        Text("Round \(roundNumber) of \(rounds)").font(.headline)
    }

    private func recordAnswer() {
        guard phase == .playing, let deadline else { return }
        guard ContinuousClock.now < deadline else {
            finishRound()
            return
        }
        answerCount += 1
        if answerCount >= target { finishRound() }
    }

    private func finishRound() {
        guard phase == .playing else { return }
        scores.append(answerCount)
        phase = .recap
        deadline = nil
    }
}
