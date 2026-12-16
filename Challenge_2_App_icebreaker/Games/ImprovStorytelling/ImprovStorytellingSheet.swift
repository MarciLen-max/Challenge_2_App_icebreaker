import SwiftUI

enum ImprovStoryStyle: String, CaseIterable {
    case inspiration = "Inspiration"
    case fun = "Fun"
    case mystery = "Mystery"
}

struct ImprovStorySetup {
    var playerCount = 3
    var style = ImprovStoryStyle.inspiration
    var usesChallengeWord = true
}

enum ImprovPalette {
    static let ink = Color(red: 0.54, green: 0.22, blue: 0.00)
    static let text = Color(red: 0.18, green: 0.15, blue: 0.23)
    static let gold = Color(red: 0.97, green: 0.78, blue: 0.40)
    static let cream = Color(red: 0.99, green: 0.94, blue: 0.77)
    static let blush = Color(red: 0.98, green: 0.95, blue: 0.95)

    static let background = LinearGradient(colors: [cream, blush], startPoint: .top, endPoint: .bottom)
}

struct ImprovStorytellingSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var setup = ImprovStorySetup()

    let onStart: (ImprovStorySetup) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                header

                Rectangle()
                    .fill(ImprovPalette.ink)
                    .frame(height: 2)
                    .padding(.horizontal, 20)

                VStack(alignment: .leading, spacing: 8) {
                    Label("# of Players", systemImage: "person.3.fill")
                        .font(.title.weight(.semibold))

                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 8) { playerOptions }
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 44), spacing: 8)], alignment: .leading) {
                            playerOptions
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 8) {
                    Label("Story Style", systemImage: "book.fill")
                        .font(.title.weight(.semibold))

                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 10) { styleOptions }
                        VStack(alignment: .leading, spacing: 4) { styleOptions }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Toggle("Challenge word?", isOn: $setup.usesChallengeWord)
                    .font(.title3.weight(.medium))
                    .tint(ImprovPalette.gold)
                    .padding(.trailing, 34)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.black)
                    .frame(width: 44, height: 44)
                    .background(.black.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button {
                onStart(setup)
            } label: {
                Text("PLAY GAME")
                    .font(.headline)
                    .foregroundStyle(ImprovPalette.text)
                    .frame(maxWidth: 300, minHeight: 47)
                    .background(ImprovPalette.gold, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.vertical, 8)
        }
        .foregroundStyle(ImprovPalette.ink)
        .fontDesign(.rounded)
        .background { ImprovPalette.background.ignoresSafeArea() }
        .presentationDragIndicator(.visible)
    }

    private var header: some View {
        VStack(spacing: 4) {
            ZStack {
                Ellipse()
                    .fill(ImprovPalette.gold)
                    .frame(width: 169, height: 141)

                Image(systemName: "book.fill")
                    .font(.system(size: 88, weight: .semibold))
            }
            .accessibilityHidden(true)

            Text("IMPROV\nSTORYTELLING")
                .font(.largeTitle.weight(.heavy))
                .accessibilityAddTraits(.isHeader)

            Text("Create a story together, one person at a time! Use your imagination, build on each other's ideas, and see where the unexpected twists take you.")
                .font(.title3.weight(.medium))
                .foregroundStyle(ImprovPalette.text)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: 355)
    }

    private var playerOptions: some View {
        ForEach(Player.supportedCounts, id: \.self) { count in
            option("\(count)", selected: setup.playerCount == count) {
                setup.playerCount = count
            }
            .accessibilityLabel("\(count) players")
        }
    }

    private var styleOptions: some View {
        ForEach(ImprovStoryStyle.allCases, id: \.self) { style in
            option(style.rawValue, selected: setup.style == style) {
                setup.style = style
            }
        }
    }

    private func option(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.title3.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .foregroundStyle(selected ? ImprovPalette.cream : ImprovPalette.ink)
                .background(selected ? ImprovPalette.ink : ImprovPalette.gold, in: .rect(cornerRadius: 11))
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

#Preview {
    Color.black.opacity(0)
        .sheet(isPresented: .constant(true)) {
            ImprovStorytellingSheet { _ in }
        }
}
