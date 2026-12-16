import SwiftUI

struct ContentView: View {
    @State private var selectedGame: Game?

    private enum Game: String, CaseIterable, Identifiable {
        case improv = "Improv Storytelling"
        case whoSaidIt = "Who Said It?"
        case linkUp = "Link’d Up"
        case commonGround = "Common Ground"

        var id: Self { self }

        var details: (description: String, icon: String, ink: Color, tint: Color) {
            switch self {
            case .improv:
                ("Create a story together, one line at a time.", "book.fill",
                 Color(red: 0.45, green: 0.2, blue: 0.1), Color(red: 1, green: 0.95, blue: 0.75))
            case .linkUp:
                ("Call out answers and beat the clock together.", "atom",
                 Color(red: 0.15, green: 0.4, blue: 0.4), Color(red: 0.75, green: 0.92, blue: 0.9))
            case .whoSaidIt:
                ("Discuss who wrote each answer, then vote privately.", "bubble.left.and.bubble.right.fill",
                 Color(red: 0.55, green: 0.1, blue: 0.25), Color(red: 0.97, green: 0.78, blue: 0.85))
            case .commonGround:
                ("Find shared answers, collect symbols, and crack the exit code.", "circle.grid.cross",
                 Color(red: 0.15, green: 0.35, blue: 0.2), Color(red: 0.85, green: 0.95, blue: 0.8))
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Image(.linkdlogo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 75)
                    .accessibilityLabel("Link’d")

                Text("Choose a game to play together on one device.")
                    .multilineTextAlignment(.center)

                ForEach(Game.allCases) { game in
                    gameCard(game)
                }
            }
            .frame(maxWidth: 540)
            .padding(20)
            .frame(maxWidth: .infinity)
        }
        .foregroundStyle(.black)
        .background {
            LinearGradient(colors: [.home, .home2], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        }
        .sheet(item: $selectedGame) { game in
            switch game {
            case .improv: ImprovStorytellingFlow()
            case .linkUp: LinkUpGameView()
            case .whoSaidIt: WhoSaidItGameView()
            case .commonGround: CommonGroundGameView()
            }
        }
    }

    private func gameCard(_ game: Game) -> some View {
        let details = game.details
        return Button {
            selectedGame = game
        } label: {
            HStack(spacing: 16) {
                Image(systemName: details.icon)
                    .font(.system(size: 28, weight: .semibold))
                    .frame(width: 62, height: 62)
                    .background(details.ink.opacity(0.12), in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(game.rawValue).font(.headline)
                    Text(details.description).font(.subheadline)
                    Label("\(Player.supportedCounts.lowerBound)–\(Player.supportedCounts.upperBound) players", systemImage: "person.3.fill")
                        .font(.caption.weight(.semibold))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .multilineTextAlignment(.leading)
            .padding(14)
            .foregroundStyle(details.ink)
            .background(details.tint, in: .rect(cornerRadius: 20))
            .overlay { RoundedRectangle(cornerRadius: 20).strokeBorder(details.ink, lineWidth: 2) }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
}
