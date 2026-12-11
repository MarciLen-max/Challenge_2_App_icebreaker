import SwiftUI

struct WhoSaidItRound {
    let prompt: String
    var answers: [WhoSaidItAnswer] = []
}

struct WhoSaidItAnswer {
    let authorID: Player.ID
    let text: String
    var guessesByVoterID: [Player.ID: Player.ID] = [:]
    var isRevealed = false
}



