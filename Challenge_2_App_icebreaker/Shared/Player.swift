import Foundation

struct Player: Identifiable {
    static let supportedCounts = 2...6

    let id = UUID()
    var name: String
}
