import SwiftUI

struct LocalGameLayout<Content: View, Footer: View>: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let tint: Color
    let canvas: Color
    @ViewBuilder let content: () -> Content
    @ViewBuilder let footer: () -> Footer

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(title)
                    .font(.largeTitle.weight(.heavy))
                    .foregroundStyle(tint)
                    .accessibilityAddTraits(.isHeader)
                content()
            }
            .frame(maxWidth: 510, alignment: .leading)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top, spacing: 0) {
            Button("Close", systemImage: "xmark") { dismiss() }
                .labelStyle(.iconOnly)
                .frame(minWidth: 44, minHeight: 44)
                .padding(.top, 16)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(canvas)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 8) { footer() }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding()
                .frame(maxWidth: .infinity)
                .background(.background)
        }
        .tint(tint)
        .fontDesign(.rounded)
        .background {
            LinearGradient(colors: [canvas, .white], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        }
        .preferredColorScheme(.light)
        .presentationDragIndicator(.visible)
    }
}
