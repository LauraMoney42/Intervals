import SwiftUI

/// KindCode branded launch splash — shown for ~2s on cold start, then fades out.
/// Matches iOS dark mode system color for consistency across all KindCode apps.
struct KindCodeSplashView: View {
    @Binding var isShowing: Bool
    @State private var opacity: Double = 1.0
    @State private var logoScale: CGFloat = 0.85

    var body: some View {
        ZStack {
            // Dark background — matches iOS dark mode system color
            Color(red: 0.11, green: 0.11, blue: 0.118) // #1C1C1E
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // KindCode logo (transparent PNG)
                Image("KindCodeLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 260, height: 260)
                    .scaleEffect(logoScale)
                    .animation(
                        .spring(response: 0.6, dampingFraction: 0.7).delay(0.1),
                        value: logoScale
                    )

                Button {
                    if let url = URL(string: "https://kindcode.us") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Text("Created by KindCode")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.655, green: 0.953, blue: 0.816),
                                    Color(red: 0.204, green: 0.831, blue: 0.600)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .tracking(0.6)
                }
                .buttonStyle(.plain)

                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .opacity(opacity)
        .onAppear {
            // Pop logo in
            logoScale = 1.0

            // Fade out after 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeOut(duration: 0.5)) {
                    opacity = 0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isShowing = false
                }
            }
        }
    }
}

#Preview {
    KindCodeSplashView(isShowing: .constant(true))
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
