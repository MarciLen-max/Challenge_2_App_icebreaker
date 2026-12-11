import Foundation

enum WhoSaidItChoice: Hashable {
    case player(Player.ID)
    case nobody
}

struct WhoSaidItAnswer {
    let author: WhoSaidItChoice
    let text: String
}

struct WhoSaidItRound {
    enum Phase {
        case writing, discussion, voting, reveal, scores
    }

    static let prompt = "What’s a fear you want to overcome?"

    let players: [Player]
    let answerCount: Int
    private(set) var phase = Phase.writing
    private(set) var answers: [WhoSaidItAnswer] = []
    private(set) var answerIndex = 0
    private(set) var playerIndex = 0
    private(set) var scores: [Player.ID: Int] = [:]
    private(set) var correctVoters: [Player.ID] = []

    var activePlayer: Player { players[playerIndex] }
    var currentAnswer: WhoSaidItAnswer { answers[answerIndex] }

    mutating func saveAnswer(_ draft: String) {
        guard phase == .writing else { return }
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        answers.append(.init(author: .player(activePlayer.id), text: text))

        if playerIndex + 1 < players.count {
            playerIndex += 1
        } else {
            let decoys = ["Going on a roller coaster", "Dancing in public", "Swimming in deep water",
                          "Calling someone on the phone", "Getting lost in a new city",
                          "Walking into a room full of strangers", "Holding a spider"]
            let fake = decoys.first { decoy in
                !answers.contains { $0.text.caseInsensitiveCompare(decoy) == .orderedSame }
            } ?? "Telling a stranger my deepest secret"
            answers = (Array(answers.shuffled().prefix(answerCount - 1)) + [
                .init(author: .nobody, text: fake)
            ]).shuffled()
            phase = .discussion
        }
    }

    mutating func startVoting() {
        guard phase == .discussion else { return }
        playerIndex = 0
        correctVoters = []
        phase = .voting
    }

    mutating func saveVote(_ choice: WhoSaidItChoice) {
        let voter = activePlayer.id
        guard phase == .voting, choice != .player(voter) else { return }
        if choice == currentAnswer.author {
            scores[voter, default: 0] += 1
            correctVoters.append(voter)
        }
        if playerIndex + 1 == players.count {
            phase = .reveal
        } else {
            playerIndex += 1
        }
    }

    mutating func advance() {
        guard phase == .reveal else { return }
        if answerIndex + 1 == answers.count {
            phase = .scores
        } else {
            answerIndex += 1
            phase = .discussion
        }
    }
}
