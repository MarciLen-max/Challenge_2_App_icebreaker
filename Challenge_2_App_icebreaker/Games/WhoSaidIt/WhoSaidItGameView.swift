import SwiftUI
import AVFoundation
import AudioToolbox

struct WhoSaidItGameView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("whoSaidIt.music") private var musicOn = false
    @AppStorage("whoSaidIt.sound") private var soundOn = true
    @State private var music: AVAudioPlayer?
    @State private var playerCount = 4
    @State private var answerCount = 3
    @State private var names = Array(repeating: "", count: Player.supportedCounts.upperBound)
    @State private var round: WhoSaidItRound?
    @State private var phoneReady = false
    @State private var draft = ""
    @State private var vote: WhoSaidItChoice?
    @State private var confirmExit = false

    private let pink = Color(red: 1, green: 0.83, blue: 0.89)
    private let berry = Color(red: 0.61, green: 0.09, blue: 0.29)

    private var activeNames: [String] {
        names.prefix(playerCount).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    private var canStart: Bool {
        activeNames.allSatisfy { !$0.isEmpty }
            && Set(activeNames.map { $0.lowercased() }).count == playerCount
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if let round {
                    gameContent(round)
                } else {
                    setup
                }
            }
            .frame(maxWidth: 510)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
        }
        .id("\(String(describing: round?.phase))-\(round?.answerIndex ?? 0)-\(round?.playerIndex ?? 0)-\(phoneReady)")
        .scrollDismissesKeyboard(.interactively)
        .foregroundStyle(berry)
        .tint(berry)
        .fontDesign(.rounded)
        .preferredColorScheme(.light)
        .presentationDragIndicator(.visible)
        .background {
            LinearGradient(colors: [pink, .white], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        }
        .safeAreaInset(edge: .top, spacing: 0) { controls }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .interactiveDismissDisabled(round != nil && round?.phase != .scores)
        .confirmationDialog("Leave this game?", isPresented: $confirmExit, titleVisibility: .visible) {
            Button("Back to Games", role: .destructive) { dismiss() }
        } message: {
            Text("The current answers and scores will be lost.")
        }
        .onAppear { updateMusic() }
        .onChange(of: musicOn) { updateMusic() }
        .onDisappear { music?.stop() }
    }

    private var controls: some View {
        HStack(spacing: 8) {
            Button {
                if let round, round.phase != .scores {
                    confirmExit = true
                } else {
                    dismiss()
                }
            } label: {
                Image(systemName: "xmark")
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
            Spacer(minLength: 0)
            chip(musicOn ? "Music On" : "Music Off", selected: musicOn) { musicOn.toggle() }
            chip(soundOn ? "Sound On" : "Sound Off", selected: soundOn) {
                soundOn.toggle()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 20)
        .padding(.bottom, 6)
        .background(pink)
    }

    private var setup: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(spacing: 12) {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 53))
                    .frame(width: 120, height: 120)
                    .background(berry.opacity(0.13), in: Circle())
                    .accessibilityHidden(true)
                heading("Who Said It?")
            }
            .frame(maxWidth: .infinity)
            Divider().overlay(berry)

            Label("# of Players", systemImage: "person.3.fill")
                .font(.title2.bold())
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 46), spacing: 8)], alignment: .leading) {
                ForEach(Player.supportedCounts, id: \.self) { count in
                    chip("\(count)", selected: playerCount == count) {
                        playerCount = count
                        answerCount = min(answerCount, count)
                    }
                    .accessibilityLabel("\(count) players")
                }
            }

            HStack {
                Text("Guessing rounds").font(.headline)
                Spacer(minLength: 8)
                Picker("Guessing rounds", selection: $answerCount) {
                    ForEach(2...playerCount, id: \.self) { count in
                        Text("\(count) rounds").tag(count)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
            }

            ForEach(0..<playerCount, id: \.self) { index in
                HStack {
                    Text("Player \(index + 1)").font(.headline)
                    TextField("Enter a name", text: $names[index])
                        .accessibilityLabel("Player \(index + 1) name")
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .background(.white.opacity(0.7), in: Capsule())
                        .overlay { Capsule().strokeBorder(berry) }
                }
            }
            Text("Use names everyone knows. Give each player a different name.")
                .font(.footnote)
                .foregroundStyle(.secondary)

            heading("How to Play?")
            VStack(alignment: .leading, spacing: 10) {
                Text("1. Pass the phone so everyone privately answers the same question.")
                Text("2. Read each question and answer aloud. Discuss who might have written it.")
                Text("3. Vote privately. Pick “Nobody wrote this” if you think it’s the fake.")
                Text("4. If it’s yours, play along and vote for someone else. Your cover vote earns no point.")
                Text("5. Each correct guess earns one point. The last vote reveals the author.")
            }
            .foregroundStyle(.primary)
        }
    }

    @ViewBuilder
    private func gameContent(_ game: WhoSaidItRound) -> some View {
        switch game.phase {
        case .writing, .voting:
            if phoneReady {
                if game.phase == .writing {
                    heading(WhoSaidItRound.prompt)
                    Text("\(game.activePlayer.name) · Player \(game.playerIndex + 1) of \(game.players.count)")
                        .font(.headline)
                    TextField("Write your answer…", text: $draft, axis: .vertical)
                        .lineLimit(5...9)
                        .foregroundStyle(.primary)
                        .padding(16)
                        .background(.white.opacity(0.7), in: .rect(cornerRadius: 14))
                        .overlay { RoundedRectangle(cornerRadius: 14).strokeBorder(berry) }
                    Text("Your name stays hidden until the reveal. The group will read this answer aloud.")
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                } else {
                    heading("Submit Your Vote")
                    Text("\(game.activePlayer.name) · Vote \(game.playerIndex + 1) of \(game.players.count)")
                        .font(.headline)
                    answerCard(game.currentAnswer)
                    Text("This sounds more like…").font(.headline)
                    VoteChoiceLayout() {
                        ForEach(game.players.filter { $0.id != game.activePlayer.id }) { player in
                            chip(player.name, selected: vote == .player(player.id)) {
                                vote = .player(player.id)
                            }
                        }
                        chip("Nobody wrote this", selected: vote == WhoSaidItChoice.nobody) {
                            vote = .nobody
                        }
                    }
                    Text("See your own answer? Pick someone else as cover. It earns no point.")
                        .font(.subheadline)
                }
            } else {
                heading("Pass the phone to \(game.activePlayer.name)")
                Image(systemName: "figure.stand")
                    .font(.system(size: 120))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 28)
                    .accessibilityHidden(true)
                Text("Private turn").font(.headline)
                    .frame(maxWidth: .infinity)
            }
        case .discussion:
            heading("Who Said This?")
            roundLabel(game)
            Label("Read the question and answer aloud. Discuss who it sounds like, then start private voting.", systemImage: "person.wave.2.fill")
                .font(.headline)
                .padding(16)
                .foregroundStyle(.white)
                .background(berry, in: .rect(cornerRadius: 14))
            answerCard(game.currentAnswer)
        case .reveal:
            heading(authorTitle(game))
            roundLabel(game)
            answerCard(game.currentAnswer)
            let correct = game.players.filter { game.correctVoters.contains($0.id) }.map(\.name)
            Text(correct.isEmpty ? "That one fooled everyone!" : "Correct guesses: " + correct.joined(separator: ", "))
                .foregroundStyle(.primary)
        case .scores:
            heading("Final Scores")
            let highestScore = game.scores.values.max() ?? 0
            let leaders = game.players.filter { game.scores[$0.id, default: 0] == highestScore }
            Text(leaders.count == 1 ? "\(leaders[0].name) wins!" : "Tie: " + leaders.map(\.name).joined(separator: ", "))
                .font(.headline)
            ForEach(game.players.sorted { game.scores[$0.id, default: 0] > game.scores[$1.id, default: 0] }) { player in
                let points = game.scores[player.id, default: 0]
                HStack {
                    Text(player.name)
                    Spacer()
                    Text(points == 1 ? "1 point" : "\(points) points")
                }
                .font(.headline)
                .foregroundStyle(.primary)
                .padding(12)
                .background(.white.opacity(0.7), in: .rect(cornerRadius: 12))
                .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(berry) }
            }
        }
    }

    @ViewBuilder
    private var footer: some View {
        VStack(spacing: 8) {
            if let game = round {
                switch game.phase {
                case .writing, .voting:
                    if !phoneReady {
                        action("I’m \(game.activePlayer.name)") { phoneReady = true }
                    } else if game.phase == .writing {
                        action(game.playerIndex + 1 == game.players.count ? "Save Answer & Start Discussion" : "Save Answer & Pass Phone") {
                            round?.saveAnswer(draft)
                            draft = ""
                            phoneReady = false
                        }
                        .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    } else {
                        let last = game.playerIndex + 1 == game.players.count
                        action(last ? "Save Vote & Reveal" : "Save Vote & Pass Phone") {
                            guard let vote else { return }
                            round?.saveVote(vote)
                            self.vote = nil
                            phoneReady = false
                            if last, soundOn { AudioServicesPlaySystemSound(1025) }
                        }
                        .disabled(vote == nil)
                    }
                case .discussion:
                    action("Start Private Voting") { round?.startVoting() }
                case .reveal:
                    action(game.answerIndex + 1 == game.answers.count ? "See Final Scores" : "Next Answer") {
                        round?.advance()
                    }
                case .scores:
                    action("Play Again") { round = nil }
                    Button("Back to Games") { dismiss() }
                        .frame(minHeight: 44)
                }
            } else {
                action("Play Game") {
                    round = WhoSaidItRound(players: activeNames.map { Player(name: $0) }, answerCount: answerCount)
                }
                .disabled(!canStart)
            }
        }
        .frame(maxWidth: 340)
        .padding(.horizontal, 24)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.96))
    }

    private func heading(_ title: String) -> some View {
        Text(title).font(.largeTitle.weight(.heavy))
            .accessibilityAddTraits(.isHeader)
    }

    private func roundLabel(_ game: WhoSaidItRound) -> some View {
        Text("Round \(game.answerIndex + 1) of \(game.answers.count)").font(.headline)
    }

    private func answerCard(_ answer: WhoSaidItAnswer) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(WhoSaidItRound.prompt).font(.title2.bold())
            Text(answer.text)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(.white.opacity(0.75), in: .rect(cornerRadius: 14))
                .overlay { RoundedRectangle(cornerRadius: 14).strokeBorder(berry) }
        }
    }

    private func authorTitle(_ game: WhoSaidItRound) -> String {
        switch game.currentAnswer.author {
        case .nobody: return "Nobody wrote it!"
        case .player(let id):
            return (game.players.first { $0.id == id }?.name ?? "A player") + " wrote it!"
        }
    }

    private func chip(
        _ title: String,
        selected: Bool,
        run: @escaping () -> Void
    ) -> some View {
        Button {
            if soundOn { AudioServicesPlaySystemSound(1104) }
            run()
        } label: {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 10)
                .frame(minWidth: 44, minHeight: 44)
                .foregroundStyle(selected ? .white : berry)
                .background(selected ? berry : .white.opacity(0.55), in: Capsule())
                .overlay { Capsule().strokeBorder(berry) }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func action(_ title: String, run: @escaping () -> Void) -> some View {
        Button {
            if soundOn { AudioServicesPlaySystemSound(1104) }
            run()
        } label: {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
    }

    private func updateMusic() {
        guard musicOn else {
            music?.pause()
            return
        }
        if music == nil, let url = Bundle.main.url(forResource: "who-said-it-loop", withExtension: "wav") {
            music = try? AVAudioPlayer(contentsOf: url)
            music?.numberOfLoops = -1
            music?.volume = 0.65
        }
        music?.play()
    }
}

#Preview {
    WhoSaidItGameView()
}


private struct VoteChoiceLayout: Layout {
    private let spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let frames = frames(for: subviews, width: proposal.width ?? .infinity)
        return CGSize(width: frames.map(\.maxX).max() ?? 0, height: frames.map(\.maxY).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let frames = frames(for: subviews, width: proposal.width ?? .infinity)
        for (subview, frame) in zip(subviews, frames) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                anchor: .topLeading,
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    private func frames(for subviews: Subviews, width: CGFloat) -> [CGRect] {
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        return subviews.map { subview in
            let idealWidth = subview.sizeThatFits(.unspecified).width
            let size = subview.sizeThatFits(ProposedViewSize(width: min(idealWidth, width), height: nil))
            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }

            let frame = CGRect(origin: CGPoint(x: x, y: y), size: size)
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            return frame
        }
    }
}
