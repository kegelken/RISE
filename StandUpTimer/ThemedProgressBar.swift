import SwiftUI

struct ThemedProgressBar: View {
    let value: Double
    let colors: ThemeColors

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(colors.progressTrack)
                    .shadow(color: .black.opacity(colors.isDark ? 0.4 : 0.08), radius: 1.5, x: 0, y: 1)
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [colors.progressStart, colors.progressEnd],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * max(0, min(1, value)))
            }
        }
        .frame(height: 8)
    }
}
